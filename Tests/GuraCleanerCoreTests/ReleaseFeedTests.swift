import Foundation
import Testing
@testable import GuraCleanerCore

private func releaseJSON(tag: String = "v0.2.0", body: String = "\"노트\"", names: [String] = ["GuraCleaner-0.2.0.zip", "GuraCleaner-0.2.0.zip.sig", "GuraCleaner-0.2.0.dmg"], scheme: String = "https") -> Data {
    let assets = names.map { "{\"name\":\"\($0)\",\"browser_download_url\":\"\(scheme)://github.com/o/r/releases/download/v0.2.0/\($0)\"}" }
    return Data("{\"tag_name\":\"\(tag)\",\"body\":\(body),\"assets\":[\(assets.joined(separator: ","))]}".utf8)
}

@Test func parsesLatestRelease() {
    let r = ReleaseFeed.parse(releaseJSON())
    #expect(r?.version == AppVersion("0.2.0"))
    #expect(r?.notes == "노트")
    #expect(r?.zipURL.absoluteString == "https://github.com/o/r/releases/download/v0.2.0/GuraCleaner-0.2.0.zip")
    #expect(r?.signatureURL.absoluteString == "https://github.com/o/r/releases/download/v0.2.0/GuraCleaner-0.2.0.zip.sig")
}

@Test func parseRejectsMalformed() {
    #expect(ReleaseFeed.parse(releaseJSON(names: ["GuraCleaner-0.2.0.zip"])) == nil)
    #expect(ReleaseFeed.parse(releaseJSON(names: ["GuraCleaner-0.1.0.zip", "GuraCleaner-0.1.0.zip.sig"])) == nil)
    #expect(ReleaseFeed.parse(releaseJSON(scheme: "http")) == nil)
    #expect(ReleaseFeed.parse(releaseJSON(tag: "latest")) == nil)
    #expect(ReleaseFeed.parse(Data("{broken".utf8)) == nil)
}

@Test func nullBodyIsEmptyNotes() {
    #expect(ReleaseFeed.parse(releaseJSON(body: "null"))?.notes == "")
}

@Test func updateOnlyWhenNewer() {
    let current = AppVersion("0.2.0")!
    #expect(ReleaseFeed.update(from: releaseJSON(), current: current) == nil)
    #expect(ReleaseFeed.update(from: releaseJSON(), current: AppVersion("0.2.1")!) == nil)
    #expect(ReleaseFeed.update(from: releaseJSON(), current: AppVersion("0.1.9")!) != nil)
}

@Test func latestReleaseURLValidatesRepository() {
    #expect(ReleaseFeed.latestReleaseURL(repository: "HongnamKim/gura-cleaner")?.absoluteString == "https://api.github.com/repos/HongnamKim/gura-cleaner/releases/latest")
    for s in ["a/b/c", "../x", "", "a b/c"] { #expect(ReleaseFeed.latestReleaseURL(repository: s) == nil, "\(s)") }
}
