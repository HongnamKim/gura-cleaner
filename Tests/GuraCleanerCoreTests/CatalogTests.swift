import Testing
@testable import GuraCleanerCore

@Test func catalogHasFourProgramsWithUniqueIDs() {
    #expect(Catalog.programs.map(\.id) == ["ahnlab-astx", "initech-crosswebex", "interezen-ipinside", "softforum-anysign"])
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
    #expect(astx.launchdServices.map(\.label) == ["com.astx.firewall.Daemon", "com.astx.firewall.Agent", "com.ahnlab.astx.astxUpdate"])
}

@Test func everyCatalogValueIsASCII() {
    // SafetyGuard의 대소문자 접기는 ASCII 이름을 기준으로 검증했다. 한국어 경로가 필요해지면 이 검사를 완화한다.
    for p in Catalog.programs {
        let values = p.paths + p.processPaths + p.launchdServices.map(\.label) + p.launchdServices.compactMap(\.plistPath)
            + p.firewallApps
        for value in values { #expect(value.unicodeScalars.allSatisfy { $0.isASCII }, "\(value)") }
    }
}
