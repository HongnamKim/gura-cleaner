import Foundation

public struct FailedItem: Sendable, Hashable {
    public let item: FoundItem
    public let reason: String
    public init(item: FoundItem, reason: String) { self.item = item; self.reason = reason }
}

public struct ProgramReport: Sendable, Hashable, Identifiable {
    public let program: SecurityProgram
    public let removed: [FoundItem]
    public let failed: [FailedItem]
    public var id: String { program.id }
    public init(program: SecurityProgram, removed: [FoundItem], failed: [FailedItem]) {
        self.program = program; self.removed = removed; self.failed = failed
    }
}

public struct RemovalReport: Sendable, Hashable {
    public let programs: [ProgramReport]
    public init(programs: [ProgramReport]) { self.programs = programs }
}

/// 제거를 실행한다. 순서는 신뢰 설정 제거(macOS 확인 창, 인증서마다) → root 스크립트(비밀번호 창) → 사용자 스크립트다.
/// 확인 창이나 비밀번호 창에서 취소하면 그 뒤로는 아무것도 지우지 않고 `ScriptRunnerError.cancelled`를 던진다.
public final class RemovalService: Sendable {
    private let planner: RemovalPlanner
    private let rescan: @Sendable ([SecurityProgram]) -> [ScanResult]
    private let trustEditor: any TrustSettingsEditor
    private let adminRunner: any ScriptRunner
    private let userRunner: any ScriptRunner

    public init(planner: RemovalPlanner, rescan: @escaping @Sendable ([SecurityProgram]) -> [ScanResult],
                trustEditor: any TrustSettingsEditor, adminRunner: any ScriptRunner, userRunner: any ScriptRunner) {
        self.planner = planner; self.rescan = rescan; self.trustEditor = trustEditor
        self.adminRunner = adminRunner; self.userRunner = userRunner
    }

    public func remove(_ selected: [ScanResult]) async throws -> RemovalReport {
        let steps = try planner.plan(selected)
        // 확인 창을 띄우기 전에 스크립트를 한 번 만들어 본다. 잘못된 값이 있으면 아무것도 하지 않고 멈춘다.
        _ = try ScriptBuilder.script(for: steps.filter { $0.step.runner != .trustSettings })

        var outcomes: [Int: StepOutcome] = [:]
        // 신뢰 제거에 실패한 인증서는 스크립트에서 지우지 않는다(숨은 신뢰 항목이 남지 않게).
        var trustFailed: Set<FoundItem> = []

        for planned in steps {
            guard case .removeTrust(let der, let admin) = planned.step else { continue }
            do {
                try await Task.detached { try self.trustEditor.removeTrust(der: der, admin: admin) }.value
                outcomes[planned.index] = .succeeded
            } catch TrustEditError.cancelled {
                throw ScriptRunnerError.cancelled
            } catch TrustEditError.failed(let message) {
                outcomes[planned.index] = .failed(message)
                trustFailed.insert(planned.item)
            }
        }

        let rootSteps = steps.filter { $0.step.runner == .rootScript && !trustFailed.contains($0.item) }
        if !rootSteps.isEmpty {
            let output = try await adminRunner.run(script: try ScriptBuilder.script(for: rootSteps))
            outcomes.merge(ResultParser.parse(output, expected: rootSteps.map(\.index))) { $1 }
        }

        let userSteps = steps.filter { $0.step.runner == .userScript && !trustFailed.contains($0.item) }
        if !userSteps.isEmpty {
            let script = try ScriptBuilder.script(for: userSteps)
            do {
                let output = try await userRunner.run(script: script)
                outcomes.merge(ResultParser.parse(output, expected: userSteps.map(\.index))) { $1 }
            } catch ScriptRunnerError.failed(let message) {
                for planned in userSteps { outcomes[planned.index] = .failed(message) }
            }
        }

        let programs = selected.map(\.program)
        let remaining = await Task.detached { self.rescan(programs) }.value
        let remainingByProgram = Dictionary(remaining.map { ($0.program.id, $0.items) }, uniquingKeysWith: +)
        return RemovalReport(programs: selected.map { result in
            report(for: result, steps: steps, outcomes: outcomes, remaining: remainingByProgram[result.program.id] ?? [])
        })
    }

    private func report(for result: ScanResult, steps: [PlannedStep], outcomes: [Int: StepOutcome],
                        remaining: [FoundItem]) -> ProgramReport {
        // 사용자 권한으로 볼 수 없는 위치는 다시 검사해도 남았는지 알 수 없다. 그 단계의 결과로만 판단한다.
        let remaining = remaining.filter { if case .uncheckedPath = $0 { return false } else { return true } }
        var removed: [FoundItem] = []
        var failed: [FailedItem] = []
        // 같은 항목은 한 번만 넣는다(예: 같은 실행 파일인 계획 프로세스 둘이 다시 뜬 프로세스 하나와 맞을 때).
        func fail(_ item: FoundItem, _ reason: String) {
            if !failed.contains(where: { $0.item == item }) { failed.append(FailedItem(item: item, reason: reason)) }
        }
        for item in result.items {
            // 한 항목이 단계 여러 개를 만들 수 있다(인증서: 신뢰 제거 + 삭제). 단계 순서로 첫 실패를 사유로 쓴다.
            let stepReason = steps.lazy.filter { removes($0, item, of: result.program.id) }.compactMap { planned -> String? in
                if case .failed(let message) = outcomes[planned.index] { return message.isEmpty ? "알 수 없는 오류" : message }
                return nil
            }.first
            // 다시 검사에서 나오면 지금 상태(신뢰를 지운 인증서, 새 PID의 프로세스)로 보고한다.
            if let current = remaining.first(where: { isSameItem($0, item) }) {
                fail(current, stepReason ?? "삭제 후에도 남아 있음")
            } else if let stepReason {
                fail(item, stepReason)
            } else {
                removed.append(item)
            }
        }
        // 계획한 항목과 맞지 않는 것(예: 처음 검사 뒤에 뜬 프로세스)도 넣는다. 위에서 넣은 것은 건너뛴다.
        for item in remaining { fail(item, "삭제 후에도 남아 있음") }
        return ProgramReport(program: result.program, removed: removed, failed: failed)
    }
}

/// 단계가 이 항목을 지우는 단계인지 본다. 프록시 예외는 여러 프로그램 것을 서비스마다 한 단계로 모아 쓰므로 서비스로 본다.
private func removes(_ planned: PlannedStep, _ item: FoundItem, of programID: String) -> Bool {
    if case .proxyBypass(let finding) = item, case .setProxyBypass(let service, _) = planned.step {
        return finding.service == service
    }
    return planned.programID == programID && planned.item == item
}

/// 다시 검사한 항목과 같은 것인지 본다. 인증서는 신뢰 설정을 지우면 신뢰 값이 바뀌므로 지문과 키체인으로,
/// 프로세스는 다시 실행되면 PID가 바뀌므로 실행 파일 경로로, 프록시 예외는 목록 전체가 바뀌므로 서비스와 값으로 비교한다.
private func isSameItem(_ a: FoundItem, _ b: FoundItem) -> Bool {
    switch (a, b) {
    case let (.certificate(x), .certificate(y)): return x.sha1 == y.sha1 && x.keychain == y.keychain
    case let (.process(x), .process(y)): return x.executablePath == y.executablePath
    case let (.proxyBypass(x), .proxyBypass(y)): return x.service == y.service && x.entry == y.entry
    default: return a == b
    }
}
