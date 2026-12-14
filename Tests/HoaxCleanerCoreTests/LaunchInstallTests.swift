import Foundation
import Testing
@testable import HoaxCleanerCore

private let bundleID = "io.github.hongnamkim.hoaxcleaner"
private let appName = "구라청소기.app"

/// 테스트마다 새 임시 폴더(Applications, Volume)와 새 UserDefaults 영역을 쓴다.
final class LaunchInstallTests {
    let root: URL
    let applications: URL
    let volume: URL
    let defaults: UserDefaults
    let suite = "hoax-test-\(UUID().uuidString)"

    init() throws {
        let fm = FileManager.default
        root = fm.temporaryDirectory.appendingPathComponent("hoax-launch-\(UUID().uuidString)")
        applications = root.appendingPathComponent("Applications")
        volume = root.appendingPathComponent("Volume")
        for dir in [applications, volume] {
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        defaults = UserDefaults(suiteName: suite)!
    }

    deinit {
        try? FileManager.default.removeItem(at: root)
        defaults.removePersistentDomain(forName: suite)
    }

    var mover: AppMover { AppMover(applicationsDirectory: applications) }

    func dmgLocation() throws -> AppLocation {
        let app = try makeFakeApp(in: volume, bundleID: bundleID, version: "0.8.1")
        return .elsewhere(original: app, readOnly: true)
    }

    @Test func readOnlyWithoutInstalledInstalls() throws {
        #expect(mover.shouldInstallOnLaunch(location: try dmgLocation(), appName: appName, ownVersion: AppVersion("0.8.1")))
    }

    @Test func readOnlyWithoutOriginalInstalls() {
        #expect(mover.shouldInstallOnLaunch(location: .elsewhere(original: nil, readOnly: true), appName: appName,
                                            ownVersion: AppVersion("0.8.1")))
    }

    @Test func writableOrApplicationsDoesNot() throws {
        let app = try makeFakeApp(in: volume, bundleID: bundleID, version: "0.8.1")
        for location in [AppLocation.elsewhere(original: app, readOnly: false), .applications, .notBundle] {
            #expect(!mover.shouldInstallOnLaunch(location: location, appName: appName, ownVersion: AppVersion("0.8.1")))
        }
    }

    @Test func newerInstalledBlocks() throws {
        _ = try makeFakeApp(in: applications, bundleID: bundleID, version: "0.9.0")
        #expect(!mover.shouldInstallOnLaunch(location: try dmgLocation(), appName: appName, ownVersion: AppVersion("0.8.1")))
    }

    @Test func sameOrOlderInstalledReplaces() throws {
        let location = try dmgLocation()
        for installed in ["0.8.1", "0.8.0"] {
            let app = try makeFakeApp(in: applications, bundleID: bundleID, version: installed)
            #expect(mover.shouldInstallOnLaunch(location: location, appName: appName, ownVersion: AppVersion("0.8.1")))
            try FileManager.default.removeItem(at: app)
        }
    }

    @Test func unknownOwnVersionDoesNot() throws {
        #expect(!mover.shouldInstallOnLaunch(location: try dmgLocation(), appName: appName, ownVersion: nil))
    }

    @Test func installedVersionReadsPlist() throws {
        #expect(mover.installedVersion(appName: appName) == nil)
        _ = try makeFakeApp(in: applications, bundleID: bundleID, version: "0.8.0")
        #expect(mover.installedVersion(appName: appName) == AppVersion("0.8.0"))
    }

    @Test func noticeTakenOnce() {
        InstallNoticeStore.save(InstallNotice(volumePath: "/Volumes/구라청소기"), to: defaults)
        #expect(InstallNoticeStore.take(from: defaults) == InstallNotice(volumePath: "/Volumes/구라청소기"))
        #expect(InstallNoticeStore.take(from: defaults) == nil)
        InstallNoticeStore.save(InstallNotice(volumePath: nil), to: defaults)
        #expect(InstallNoticeStore.take(from: defaults) == InstallNotice(volumePath: nil))
        #expect(InstallNoticeStore.take(from: defaults) == nil)
    }
}
