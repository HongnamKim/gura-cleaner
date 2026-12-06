import CryptoKit
import Foundation
@testable import GuraCleanerCore

struct TestSupportError: Error, CustomStringConvertible {
    let description: String
}

private func runOrThrow(_ executable: String, _ arguments: [String]) throws {
    let r = CommandRunner.run(executable, arguments)
    guard r.status == 0 else { throw TestSupportError(description: "\(executable) \(arguments): \(r.stderr)") }
}

/// 가짜 앱 번들을 만든다. 실행 파일은 /usr/bin/true 복사본이고 ad-hoc 서명한다.
/// minimumSystemVersion을 주면 LSMinimumSystemVersion으로 넣는다.
func makeFakeApp(in dir: URL, name: String = "구라청소기.app", bundleID: String, version: String,
                 minimumSystemVersion: String? = nil) throws -> URL {
    let fm = FileManager.default
    let app = dir.appendingPathComponent(name)
    let macOS = app.appendingPathComponent("Contents/MacOS")
    try fm.createDirectory(at: macOS, withIntermediateDirectories: true)
    var info: [String: Any] = [
        "CFBundleIdentifier": bundleID,
        "CFBundleShortVersionString": version,
        "CFBundleVersion": version,
        "CFBundleExecutable": "GuraCleaner",
        "CFBundlePackageType": "APPL",
    ]
    if let minimumSystemVersion { info["LSMinimumSystemVersion"] = minimumSystemVersion }
    let data = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
    try data.write(to: app.appendingPathComponent("Contents/Info.plist"))
    try fm.copyItem(at: URL(fileURLWithPath: "/usr/bin/true"), to: macOS.appendingPathComponent("GuraCleaner"))
    try runOrThrow("/usr/bin/codesign", ["--force", "--sign", "-", app.path])
    return app
}

/// `ditto -c -k`로 zip을 만든다. 항목이 여러 개면 임시 폴더에 모아 그 내용을 압축한다.
func zip(_ items: [URL], to destination: URL) throws {
    if items.count == 1 {
        try runOrThrow("/usr/bin/ditto", ["-c", "-k", "--keepParent", items[0].path, destination.path])
        return
    }
    let fm = FileManager.default
    let staging = fm.temporaryDirectory.appendingPathComponent("gura-zip-\(UUID().uuidString)")
    try fm.createDirectory(at: staging, withIntermediateDirectories: true)
    defer { try? fm.removeItem(at: staging) }
    for item in items {
        try runOrThrow("/usr/bin/ditto", [item.path, staging.appendingPathComponent(item.lastPathComponent).path])
    }
    try runOrThrow("/usr/bin/ditto", ["-c", "-k", staging.path, destination.path])
}

/// 테스트 안에서 만든 키. 개인 키와 공개 키 base64를 돌려준다.
func testKey() -> (privateKey: Curve25519.Signing.PrivateKey, publicKey: String) {
    let key = Curve25519.Signing.PrivateKey()
    return (key, key.publicKey.rawRepresentation.base64EncodedString())
}

/// `<파일>.sig`에 서명의 base64 한 줄을 쓰고 그 주소를 돌려준다.
func signFile(_ file: URL, key: Curve25519.Signing.PrivateKey) throws -> URL {
    let signature = try key.signature(for: Data(contentsOf: file))
    let url = URL(fileURLWithPath: file.path + ".sig")
    try Data((signature.base64EncodedString() + "\n").utf8).write(to: url)
    return url
}
