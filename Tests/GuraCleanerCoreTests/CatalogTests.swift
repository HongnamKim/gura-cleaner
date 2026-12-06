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
        for path in p.processPaths { #expect(path.hasPrefix("/")) }
        #expect(!(p.launchdServices.isEmpty && p.paths.isEmpty && p.certificates.isEmpty))
    }
}

@Test func astxUsesLabelsFromPlistNotFileNames() {
    let astx = Catalog.programs[0]
    #expect(astx.launchdServices.map(\.label) == ["com.astx.firewall.Daemon", "com.astx.firewall.Agent", "com.ahnlab.astx.astxUpdate"])
}
