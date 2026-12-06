import Foundation
import Testing
@testable import GuraCleanerCore

private let bundleID = "io.github.hongnamkim.guracleaner"
private let quarantine = "com.apple.quarantine"

/// 테스트마다 새 임시 폴더를 쓴다. 가짜 trash는 이 폴더의 Trash/로 옮긴다.
final class AppMoverTests {
    let root: URL
    let applications: URL
    let downloads: URL
    let trashDir: URL

    init() throws {
        let fm = FileManager.default
        root = fm.temporaryDirectory.appendingPathComponent("gura-mover-\(UUID().uuidString)")
        applications = root.appendingPathComponent("Applications")
        downloads = root.appendingPathComponent("Downloads")
        trashDir = root.appendingPathComponent("Trash")
        for dir in [applications, downloads, trashDir] {
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }

    deinit { try? FileManager.default.removeItem(at: root) }

    var mover: AppMover {
        let trashDir = trashDir
        return AppMover(applicationsDirectory: applications, trash: { url in
            let target = trashDir.appendingPathComponent("\(UUID().uuidString)-\(url.lastPathComponent)")
            try FileManager.default.moveItem(at: url, to: target)
        })
    }

    var trashed: [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: trashDir.path)) ?? []).sorted()
    }

    func version(of app: URL) throws -> String? {
        let data = try Data(contentsOf: app.appendingPathComponent("Contents/Info.plist"))
        return (try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])?["CFBundleShortVersionString"] as? String
    }

    func exists(_ url: URL) -> Bool { FileManager.default.fileExists(atPath: url.path) }

    @Test func locationClassification() throws {
        let inApplications = try makeFakeApp(in: applications, bundleID: bundleID, version: "0.1.0")
        let inDownloads = try makeFakeApp(in: downloads, bundleID: bundleID, version: "0.1.0")
        #expect(mover.location(bundleURL: inApplications, isTranslocated: false, originalURL: nil) == .applications)
        #expect(mover.location(bundleURL: inDownloads, isTranslocated: false, originalURL: nil)
            == .elsewhere(original: inDownloads, readOnly: false))
        #expect(mover.location(bundleURL: inDownloads, isTranslocated: true, originalURL: nil)
            == .elsewhere(original: nil, readOnly: true))
        #expect(mover.location(bundleURL: URL(fileURLWithPath: "/x/GuraCleaner"), isTranslocated: false, originalURL: nil)
            == .notBundle)
    }

    @Test func readOnlyOriginalIsKept() throws {
        let app = try makeFakeApp(in: downloads, bundleID: bundleID, version: "0.2.0")
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: downloads.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: downloads.path) }
        let location = mover.location(bundleURL: app, isTranslocated: false, originalURL: nil)
        #expect(location == .elsewhere(original: app, readOnly: true))
        let moved = try mover.moveToApplications(bundleURL: app, location: location)
        #expect(exists(moved))
        #expect(exists(app))
        #expect(trashed.isEmpty)
    }

    @Test func movesAndTrashesOriginal() throws {
        let app = try makeFakeApp(in: downloads, bundleID: bundleID, version: "0.2.0")
        let location = mover.location(bundleURL: app, isTranslocated: false, originalURL: nil)
        let moved = try mover.moveToApplications(bundleURL: app, location: location)
        #expect(moved.standardizedFileURL.path == applications.appendingPathComponent("구라청소기.app").standardizedFileURL.path)
        #expect(exists(moved))
        #expect(!exists(app))
        #expect(trashed.count == 1)
        let left = try FileManager.default.contentsOfDirectory(atPath: applications.path)
        #expect(!left.contains { $0.contains(".moving-") })
    }

    @Test func replacesExistingAppViaTrash() throws {
        let old = try makeFakeApp(in: applications, bundleID: bundleID, version: "0.1.0")
        let app = try makeFakeApp(in: downloads, bundleID: bundleID, version: "0.2.0")
        let location = mover.location(bundleURL: app, isTranslocated: false, originalURL: nil)
        let moved = try mover.moveToApplications(bundleURL: app, location: location)
        #expect(try version(of: moved) == "0.2.0")
        #expect(exists(old))
        let trashedOld = try trashed.map { try version(of: trashDir.appendingPathComponent($0)) }
        #expect(trashedOld.contains("0.1.0"))
        #expect(trashed.count == 2)
    }

    @Test func removesQuarantine() throws {
        let app = try makeFakeApp(in: downloads, bundleID: bundleID, version: "0.2.0")
        let plist = app.appendingPathComponent("Contents/Info.plist")
        for path in [app.path, plist.path] {
            #expect(CommandRunner.run("/usr/bin/xattr", ["-w", quarantine, "0083;00000000;Safari;", path]).status == 0)
        }
        let location = mover.location(bundleURL: app, isTranslocated: false, originalURL: nil)
        let moved = try mover.moveToApplications(bundleURL: app, location: location)
        #expect(CommandRunner.run("/usr/bin/xattr", ["-p", quarantine, moved.path]).status != 0)
        #expect(CommandRunner.run("/usr/bin/xattr", ["-p", quarantine, moved.appendingPathComponent("Contents/Info.plist").path]).status != 0)
    }

    @Test func failureLeavesEverything() throws {
        let old = try makeFakeApp(in: applications, bundleID: bundleID, version: "0.1.0")
        let app = try makeFakeApp(in: downloads, bundleID: bundleID, version: "0.2.0")
        let location = mover.location(bundleURL: app, isTranslocated: false, originalURL: nil)
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: applications.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: applications.path) }
        #expect(throws: (any Error).self) { try mover.moveToApplications(bundleURL: app, location: location) }
        #expect(exists(app))
        #expect(try version(of: old) == "0.1.0")
        #expect(trashed.isEmpty)
        let left = try FileManager.default.contentsOfDirectory(atPath: applications.path)
        #expect(left == ["구라청소기.app"])
    }

    @Test func translocatedFromApplicationsKeepsNewCopy() throws {
        let old = try makeFakeApp(in: applications, bundleID: bundleID, version: "0.1.0")
        let other = root.appendingPathComponent("translocated")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let copy = try makeFakeApp(in: other, bundleID: bundleID, version: "0.2.0")
        let location = mover.location(bundleURL: copy, isTranslocated: true, originalURL: old)
        #expect(location == .elsewhere(original: old, readOnly: false))
        let moved = try mover.moveToApplications(bundleURL: copy, location: location)
        #expect(try version(of: moved) == "0.2.0")
        #expect(trashed.count == 1)
        #expect(try version(of: trashDir.appendingPathComponent(trashed[0])) == "0.1.0")
    }
}
