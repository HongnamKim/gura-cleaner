import Foundation
import Combine

@MainActor
public final class AppModel: ObservableObject {
    public enum Phase: Equatable {
        case scanning, ready, confirming, removing, finished(RemovalReport), failed(String)
    }

    @Published public private(set) var phase: Phase = .scanning
    @Published public private(set) var results: [ScanResult] = []
    @Published public var selectedIDs: Set<String> = []

    private let scan: @Sendable () async -> [ScanResult]
    private let remove: @Sendable ([ScanResult]) async throws -> RemovalReport

    public init(scan: @escaping @Sendable () async -> [ScanResult],
                remove: @escaping @Sendable ([ScanResult]) async throws -> RemovalReport) {
        self.scan = scan
        self.remove = remove
    }

    public var selectedResults: [ScanResult] { results.filter { selectedIDs.contains($0.id) } }

    public var canRemove: Bool { phase == .ready && !selectedIDs.isEmpty }

    /// 제거 중에는 앱을 끝내지 않는다. 앱이 끝나도 관리자 암호 창의 osascript는 남아서, 암호를 넣으면 root 스크립트를 실행한다.
    public var canQuit: Bool { phase != .removing }

    /// 선택한 결과의 인증서 항목마다 관리자·사용자 신뢰 설정 개수를 더한다(macOS 확인 창 수).
    public var trustPromptCount: Int {
        selectedResults.flatMap(\.items).reduce(0) { sum, item in
            guard case .certificate(let cert) = item else { return sum }
            return sum + (cert.adminTrusted ? 1 : 0) + (cert.userTrusted ? 1 : 0)
        }
    }

    public func rescan() async {
        phase = .scanning
        let found = await scan()
        results = found
        selectedIDs = Set(found.map(\.id))
        phase = .ready
    }

    public func requestRemoval() {
        if canRemove { phase = .confirming }
    }

    public func cancelConfirmation() {
        if phase == .confirming { phase = .ready }
    }

    public func confirmRemoval() async {
        guard phase == .confirming else { return }
        let selected = selectedResults
        phase = .removing
        do {
            phase = .finished(try await remove(selected))
        } catch ScriptRunnerError.cancelled {
            // 신뢰 제거가 일부 끝났을 수 있으니 다시 검사해서 현재 상태를 보여 준다.
            await rescan()
        } catch ScriptRunnerError.failed(let message) {
            phase = .failed(message)
        } catch {
            phase = .failed("문제가 생겼습니다: \(error)")
        }
    }

    public func finishAndRescan() async { await rescan() }
}
