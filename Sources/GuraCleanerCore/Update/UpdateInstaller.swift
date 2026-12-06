import Foundation

public enum UpdateError: Error, Equatable, Sendable {
    case downloadFailed, badSignature, invalidPackage, incompatible, notWritable, failed(String)

    public var reason: String {
        switch self {
        case .downloadFailed: return "내려받지 못했습니다"
        case .badSignature: return "서명이 맞지 않습니다"
        case .invalidPackage: return "받은 파일이 올바르지 않습니다"
        case .incompatible: return "이 Mac에서는 새 버전을 쓸 수 없습니다"
        case .notWritable: return "응용 프로그램 폴더에 쓸 권한이 없습니다. 관리자 계정에서 업데이트해 주세요"
        case .failed(let message): return message.isEmpty ? "알 수 없는 오류" : message
        }
    }
}

/// 받은 업데이트 zip을 확인하고 지금 앱을 새 앱으로 바꾼다.
public struct UpdateInstaller: Sendable {
    let publicKey: String
    let currentApp: URL
    let bundleID: String
    let currentVersion: AppVersion
    let run: @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String)

    public init(publicKey: String, currentApp: URL, bundleID: String, currentVersion: AppVersion,
                run: @escaping @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String) = { CommandRunner.run($0, $1) }) {
        self.publicKey = publicKey
        self.currentApp = currentApp
        self.bundleID = bundleID
        self.currentVersion = currentVersion
        self.run = run
    }

    /// 서명 확인 → `ditto -x -k`로 풀기 → 검증 → currentApp 교체. 실패하면 UpdateError를 던지고 currentApp은 그대로 둔다.
    public func install(zip: URL, signature: URL, version: AppVersion) throws {
        // 서명을 읽지 못하거나 확인하지 못하면 맞지 않는 것으로 본다.
        guard let data = try? Data(contentsOf: zip),
              let sig = try? String(contentsOf: signature, encoding: .utf8),
              UpdateSignature.isValid(data, signature: sig, publicKey: publicKey)
        else { throw UpdateError.badSignature }

        let fm = FileManager.default
        let work: URL
        do {
            // 지금 앱과 같은 볼륨의 작업 폴더. 교체를 한 번에 할 수 있다.
            work = try fm.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: currentApp, create: true)
        } catch {
            throw UpdateError.notWritable
        }
        defer { try? fm.removeItem(at: work) }

        guard run("/usr/bin/ditto", ["-x", "-k", zip.path, work.path]).status == 0 else { throw UpdateError.invalidPackage }
        let newApp = try validatedApp(in: work, version: version)

        do {
            _ = try fm.replaceItemAt(currentApp, withItemAt: newApp)
        } catch {
            throw Self.isPermissionError(error) ? UpdateError.notWritable : UpdateError.failed(error.localizedDescription)
        }
    }

    /// 푼 폴더에 지금 앱 이름의 폴더 하나만 있고, ID·버전·코드 서명이 맞고 이 Mac에서 열 수 있으면 그 앱 주소를 돌려준다.
    private func validatedApp(in folder: URL, version: AppVersion) throws -> URL {
        let fm = FileManager.default
        guard let entries = try? fm.contentsOfDirectory(atPath: folder.path),
              entries.count == 1, entries[0] == currentApp.lastPathComponent
        else { throw UpdateError.invalidPackage }
        let app = folder.appendingPathComponent(entries[0])
        // attributesOfItem은 심볼릭 링크를 따라가지 않는다.
        guard let type = try? fm.attributesOfItem(atPath: app.path)[.type] as? FileAttributeType,
              type == .typeDirectory
        else { throw UpdateError.invalidPackage }

        guard let plistData = try? Data(contentsOf: app.appendingPathComponent("Contents/Info.plist")),
              let info = try? PropertyListSerialization.propertyList(from: plistData, format: nil) as? [String: Any],
              info["CFBundleIdentifier"] as? String == bundleID,
              let short = info["CFBundleShortVersionString"] as? String,
              let appVersion = AppVersion(short),
              appVersion == version, appVersion > currentVersion
        else { throw UpdateError.invalidPackage }

        guard run("/usr/bin/codesign", ["--verify", "--deep", "--strict", app.path]).status == 0 else {
            throw UpdateError.invalidPackage
        }
        // 지금 앱을 이 Mac에서 열리지 않는 앱으로 바꾸지 않는다.
        guard Self.runsOnThisMac(app, info: info) else { throw UpdateError.incompatible }
        return app
    }

    /// 최소 macOS(LSMinimumSystemVersion)가 지금 macOS 이하이고, 실행 파일에 지금 프로세스의 아키텍처가 있는지 본다.
    /// 최소 macOS 값이 없으면 통과, 읽을 수 없으면 실패다.
    private static func runsOnThisMac(_ app: URL, info: [String: Any]) -> Bool {
        if let value = info["LSMinimumSystemVersion"] {
            guard let text = value as? String, !text.hasPrefix("v"),
                  let minimum = AppVersion(text), minimum.components.count <= 3
            else { return false }
            let c = minimum.components + [0, 0]
            let system = OperatingSystemVersion(majorVersion: c[0], minorVersion: c[1], patchVersion: c[2])
            guard ProcessInfo.processInfo.isOperatingSystemAtLeast(system) else { return false }
        }
        #if arch(arm64)
        let architecture = NSBundleExecutableArchitectureARM64
        #else
        let architecture = NSBundleExecutableArchitectureX86_64
        #endif
        return Bundle(url: app)?.executableArchitectures?.contains { $0.intValue == architecture } ?? false
    }

    /// 권한 오류인지 오류와 그 밑의 오류(NSUnderlyingErrorKey)를 따라가며 본다.
    private static func isPermissionError(_ error: Error) -> Bool {
        var current: NSError? = error as NSError
        while let e = current {
            if e.domain == NSCocoaErrorDomain, e.code == NSFileWriteNoPermissionError { return true }
            if e.domain == NSPOSIXErrorDomain, e.code == Int(EACCES) || e.code == Int(EPERM) { return true }
            current = e.userInfo[NSUnderlyingErrorKey] as? NSError
        }
        return false
    }
}
