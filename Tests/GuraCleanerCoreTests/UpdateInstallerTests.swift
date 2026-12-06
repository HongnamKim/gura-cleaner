import CryptoKit
import Foundation
import Testing
@testable import GuraCleanerCore

private let bundleID = "io.github.hongnamkim.guracleaner"

/// 테스트마다 새 임시 폴더를 쓴다. 끝나면 폴더를 지운다.
final class UpdateInstallerTests {
    let root: URL
    let applications: URL
    let key = testKey()
    /// ditto에 넘긴 풀기 대상(작업 폴더). install이 끝난 뒤 남아 있으면 안 된다.
    let dittoDestinations = Box<[String]>()

    init() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("gura-update-\(UUID().uuidString)")
        applications = root.appendingPathComponent("Applications")
        try FileManager.default.createDirectory(at: applications, withIntermediateDirectories: true)
    }

    deinit { try? FileManager.default.removeItem(at: root) }

    var currentApp: URL { applications.appendingPathComponent("구라청소기.app") }

    func makeCurrentApp(version: String = "0.1.0") throws {
        _ = try makeFakeApp(in: applications, bundleID: bundleID, version: version)
    }

    /// 새 앱을 Applications 밖의 빌드 폴더에 만든다.
    func newApp(name: String = "구라청소기.app", bundleID: String = bundleID, version: String = "0.2.0",
                minimumSystemVersion: String? = nil) throws -> URL {
        let dir = root.appendingPathComponent("build-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return try makeFakeApp(in: dir, name: name, bundleID: bundleID, version: version,
                               minimumSystemVersion: minimumSystemVersion)
    }

    /// 앱들을 zip하고 서명한다. signer를 주면 그 키로 서명한다.
    func package(_ apps: [URL], signer: Curve25519.Signing.PrivateKey? = nil) throws -> (zip: URL, sig: URL) {
        let zipURL = try downloadZipURL()
        try zip(apps, to: zipURL)
        return (zipURL, try signFile(zipURL, key: signer ?? key.privateKey))
    }

    func downloadZipURL() throws -> URL {
        let dir = root.appendingPathComponent("download-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("GuraCleaner-0.2.0.zip")
    }

    func install(_ pkg: (zip: URL, sig: URL), version: String = "0.2.0", currentVersion: String = "0.1.0") throws {
        let destinations = dittoDestinations
        let installer = UpdateInstaller(publicKey: key.publicKey, currentApp: currentApp, bundleID: bundleID,
                                        currentVersion: AppVersion(currentVersion)!) { executable, arguments in
            if executable == "/usr/bin/ditto", let destination = arguments.last { destinations.value.append(destination) }
            return CommandRunner.run(executable, arguments)
        }
        defer {
            for path in destinations.value {
                #expect(!FileManager.default.fileExists(atPath: path), "작업 폴더가 남았다: \(path)")
            }
        }
        try installer.install(zip: pkg.zip, signature: pkg.sig, version: AppVersion(version)!)
    }

    func installedVersion() throws -> String? {
        let data = try Data(contentsOf: currentApp.appendingPathComponent("Contents/Info.plist"))
        let info = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        return info?["CFBundleShortVersionString"] as? String
    }

    @Test func installsValidUpdate() throws {
        try makeCurrentApp()
        try install(package([newApp()]))
        #expect(try installedVersion() == "0.2.0")
        #expect(!dittoDestinations.value.isEmpty)
    }

    @Test func rejectsBadSignature() throws {
        try makeCurrentApp()
        let pkg = try package([newApp()], signer: Curve25519.Signing.PrivateKey())
        #expect(throws: UpdateError.badSignature) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
        #expect(dittoDestinations.value.isEmpty)
    }

    @Test func rejectsTwoApps() throws {
        try makeCurrentApp()
        let pkg = try package([newApp(), newApp(name: "다른이름.app")])
        #expect(throws: UpdateError.invalidPackage) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
        #expect(!dittoDestinations.value.isEmpty)
    }

    @Test func rejectsWrongName() throws {
        try makeCurrentApp()
        let pkg = try package([newApp(name: "다른이름.app")])
        #expect(throws: UpdateError.invalidPackage) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
    }

    @Test func rejectsSymlinkedApp() throws {
        try makeCurrentApp()
        // 최상위 구라청소기.app이 다른 곳의 올바른 0.2.0 앱을 가리키는 심볼릭 링크인 zip
        let target = try newApp()
        let dir = root.appendingPathComponent("link-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(at: dir.appendingPathComponent("구라청소기.app"), withDestinationURL: target)
        // --keepParent로 링크를 직접 넘기면 ditto가 링크를 따라간다. 링크를 담은 폴더의 내용을 압축해야 링크로 들어간다.
        let zipURL = try downloadZipURL()
        try #require(CommandRunner.run("/usr/bin/ditto", ["-c", "-k", dir.path, zipURL.path]).status == 0)
        let pkg = (zip: zipURL, sig: try signFile(zipURL, key: key.privateKey))
        #expect(throws: UpdateError.invalidPackage) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
        let type = try FileManager.default.attributesOfItem(atPath: currentApp.path)[.type] as? FileAttributeType
        #expect(type == .typeDirectory)
    }

    @Test func rejectsOtherBundleID() throws {
        try makeCurrentApp()
        let pkg = try package([newApp(bundleID: "com.example.other")])
        #expect(throws: UpdateError.invalidPackage) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
    }

    @Test func rejectsLowerVersion() throws {
        try makeCurrentApp(version: "0.2.0")
        let pkg = try package([newApp(version: "0.1.5")])
        #expect(throws: UpdateError.invalidPackage) {
            try self.install(pkg, version: "0.1.5", currentVersion: "0.2.0")
        }
        #expect(try installedVersion() == "0.2.0")
    }

    @Test func rejectsSameVersion() throws {
        try makeCurrentApp(version: "0.2.0")
        let pkg = try package([newApp(version: "0.2.0")])
        #expect(throws: UpdateError.invalidPackage) {
            try self.install(pkg, version: "0.2.0", currentVersion: "0.2.0")
        }
        #expect(try installedVersion() == "0.2.0")
    }

    @Test func rejectsVersionMismatch() throws {
        try makeCurrentApp()
        let pkg = try package([newApp(version: "0.2.0")])
        #expect(throws: UpdateError.invalidPackage) { try self.install(pkg, version: "0.3.0") }
        #expect(try installedVersion() == "0.1.0")
    }

    @Test func rejectsTamperedBundle() throws {
        try makeCurrentApp()
        let app = try newApp()
        let executable = app.appendingPathComponent("Contents/MacOS/GuraCleaner")
        // 끝 바이트는 코드 서명 덧붙임이라 해시 대상이 아니다. 가운데 바이트는 코드 영역에 든다.
        var bytes = try Data(contentsOf: executable)
        bytes[bytes.count / 2] ^= 0xFF
        try bytes.write(to: executable)
        try #require(CommandRunner.run("/usr/bin/codesign", ["--verify", "--deep", "--strict", app.path]).status != 0,
                     "변조가 코드 서명을 깨야 이 테스트가 의미 있다")
        let pkg = try package([app])
        #expect(throws: UpdateError.invalidPackage) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
    }

    @Test func rejectsNewerMinimumSystem() throws {
        try makeCurrentApp()
        let pkg = try package([newApp(minimumSystemVersion: "99.0")])
        #expect(throws: UpdateError.incompatible) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
    }

    @Test func rejectsUnreadableMinimumSystem() throws {
        try makeCurrentApp()
        let pkg = try package([newApp(minimumSystemVersion: "열셋")])
        #expect(throws: UpdateError.incompatible) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
    }

    @Test func installsWithSupportedMinimumSystem() throws {
        try makeCurrentApp()
        try install(package([newApp(minimumSystemVersion: "13.0")]))
        #expect(try installedVersion() == "0.2.0")
    }

    @Test func rejectsOtherArchitecture() throws {
        try makeCurrentApp()
        let app = try newApp()
        // /usr/bin/true는 유니버설이다. 실행 파일을 이 Mac에 없는 아키텍처 하나로 줄이고 다시 서명한다.
        #if arch(arm64)
        let other = "x86_64"
        #else
        let other = "arm64e"
        #endif
        let executable = app.appendingPathComponent("Contents/MacOS/GuraCleaner")
        let thin = root.appendingPathComponent("thin-\(UUID().uuidString)")
        try #require(CommandRunner.run("/usr/bin/lipo", [executable.path, "-thin", other, "-output", thin.path]).status == 0)
        try FileManager.default.removeItem(at: executable)
        try FileManager.default.moveItem(at: thin, to: executable)
        try #require(CommandRunner.run("/usr/bin/codesign", ["--force", "--sign", "-", app.path]).status == 0)
        let pkg = try package([app])
        #expect(throws: UpdateError.incompatible) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
    }

    @Test func unwritableDestinationKeepsOldApp() throws {
        try makeCurrentApp()
        let pkg = try package([newApp()])
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: applications.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: applications.path) }
        #expect(throws: UpdateError.notWritable) { try self.install(pkg) }
        #expect(try installedVersion() == "0.1.0")
    }

    @Test func errorReasons() {
        #expect(UpdateError.downloadFailed.reason == "내려받지 못했습니다")
        #expect(UpdateError.badSignature.reason == "서명이 맞지 않습니다")
        #expect(UpdateError.invalidPackage.reason == "받은 파일이 올바르지 않습니다")
        #expect(UpdateError.incompatible.reason == "이 Mac에서는 새 버전을 쓸 수 없습니다")
        #expect(UpdateError.notWritable.reason == "응용 프로그램 폴더에 쓸 권한이 없습니다. 관리자 계정에서 업데이트해 주세요")
        #expect(UpdateError.failed("디스크가 가득 찼습니다").reason == "디스크가 가득 찼습니다")
        #expect(UpdateError.failed("").reason == "알 수 없는 오류")
    }
}
