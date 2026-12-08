import Foundation
import Testing
@testable import GuraCleanerCore

@Test func catalogListsProgramsInOrderWithUniqueIDs() {
    // 앞 4개의 순서는 다른 테스트가 Catalog.programs[n]으로 쓴다. 새 제품은 뒤에 붙인다.
    let ids = Catalog.programs.map(\.id)
    #expect(ids == ["ahnlab-astx", "initech-crosswebex", "interezen-ipinside", "softforum-anysign",
                    "wizvera-veraport", "wizvera-delfino", "raon-touchen-nxkey", "raon-touchenex", "iniline-crossex-service",
                    "inca-nprotect", "markany-masafeviewer", "dreamsecurity-magicline4nx",
                    "raonwiz-raonk", "ahnlab-aos-firewall", "raon-kscertrelay",
                    "coocon-isasservice", "signkorea-skcertservice", "raon-keysharpbiz", "raon-touchen-nxfirewall"])
    #expect(Set(ids).count == ids.count)
}

// 지워서 되돌릴 수 없는 설치 변경은 되돌리지 않고 화면에 안내만 한다(2026-12-08 소유자 결정).
@Test func changesWeDoNotRevertAreShownAsNotices() {
    let notices = Dictionary(uniqueKeysWithValues: Catalog.programs.compactMap { p in p.notice.map { (p.id, $0) } })
    #expect(Set(notices.keys) == ["raon-touchen-nxkey", "inca-nprotect", "markany-masafeviewer", "coocon-isasservice",
                                  "signkorea-skcertservice"])
    #expect(notices["raon-touchen-nxkey"]?.contains("/Library/Google") == true)
    #expect(notices["inca-nprotect"]?.contains("시스템 확장") == true)
    #expect(notices["markany-masafeviewer"]?.contains("LaunchServices") == true)
    #expect(notices["coocon-isasservice"]?.contains("로그인 항목") == true)
    #expect(notices["signkorea-skcertservice"]?.contains("로그인 항목") == true)
}

// docs/removal-scope.md는 사용자가 보는 삭제 범위 목록이다. 목록을 고치면 문서도 고쳐야 이 테스트가 통과한다.
@Test func removalScopeDocumentListsEveryCatalogValue() throws {
    let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().appendingPathComponent("docs/removal-scope.md")
    let doc = try String(contentsOf: url, encoding: .utf8)
    for p in Catalog.programs {
        #expect(doc.contains("## \(p.name)"), "\(p.id)")
        var values = p.launchdServices.map(\.label) + p.launchdServices.compactMap(\.plistPath)
            + p.processPaths + p.paths + p.receiptIDs + p.firewallApps + p.proxyBypassEntries.map(\.value)
        for matcher in p.certificates {
            switch matcher {
            case .sha1(let h): values.append(h)
            case .selfSignedSubject(let dn): values += dn.attributes.filter { $0.oid == "2.5.4.3" }.map(\.value)
            }
        }
        for value in values { #expect(doc.contains("`\(value)`"), "\(p.id): \(value)") }
    }
}

@Test func everyCatalogPathPassesSafetyGuard() throws {
    for p in Catalog.programs { for path in p.paths { _ = try SafetyGuard.validatedPath(path, home: "/Users/tester") } }
}

@Test func everyValueHasSafeFormat() {
    let label = #/^[A-Za-z0-9._-]+$/#, sha1 = #/^[0-9A-F]{40}$/#   // Swift 5 모드에서는 #/…/# 형식을 쓴다
    for p in Catalog.programs {
        for s in p.launchdServices { #expect(s.label.wholeMatch(of: label) != nil) }
        for case .sha1(let h) in p.certificates { #expect(h.wholeMatch(of: sha1) != nil) }
        for id in p.receiptIDs { #expect(id.wholeMatch(of: label) != nil) }
        for path in p.processPaths + p.firewallApps { #expect(path.hasPrefix("/")) }
        // 프록시 예외 값은 공백 없이 한 항목이어야 하고, networksetup이 옵션이나 "목록 비우기"로 읽지 않아야 한다.
        for entry in p.proxyBypassEntries {
            #expect(entry.value.wholeMatch(of: #/^[A-Za-z0-9.:*/_-]+$/#) != nil && !entry.value.hasPrefix("-")
                    && entry.value.lowercased() != "empty", "\(entry.value)")
        }
        #expect(!(p.launchdServices.isEmpty && p.paths.isEmpty && p.certificates.isEmpty))
    }
}

@Test func astxUsesLabelsFromPlistNotFileNames() {
    let astx = Catalog.programs[0]
    // 에이전트는 사용자 영역과 시스템 영역(명령줄 설치 직후)에서 모두 내린다.
    #expect(astx.launchdServices.map(\.label) == ["com.astx.firewall.Daemon", "com.astx.firewall.Agent", "com.astx.firewall.Agent",
                                                  "com.ahnlab.astx.astxUpdate"])
}

@Test func everyCatalogValueIsASCII() {
    // SafetyGuard의 대소문자 접기는 ASCII 이름을 기준으로 검증했다. 한국어 경로가 필요해지면 이 검사를 완화한다.
    for p in Catalog.programs {
        let values = p.paths + p.processPaths + p.launchdServices.map(\.label) + p.launchdServices.compactMap(\.plistPath)
            + p.firewallApps
        for value in values { #expect(value.unicodeScalars.allSatisfy { $0.isASCII }, "\(value)") }
    }
}
