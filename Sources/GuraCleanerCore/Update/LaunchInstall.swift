import Foundation

extension AppMover {
    /// applicationsDirectory/<appName>에 설치된 앱의 버전. 없거나 읽지 못하면 nil.
    public func installedVersion(appName: String) -> AppVersion? {
        let plist = applicationsDirectory.appendingPathComponent(appName).appendingPathComponent("Contents/Info.plist")
        guard let data = try? Data(contentsOf: plist),
              let info = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let text = info["CFBundleShortVersionString"] as? String
        else { return nil }
        return AppVersion(text)
    }

    /// DMG처럼 읽기 전용인 곳에서 켜졌고, 응용 프로그램 폴더에 더 새 버전이 없으면 켜지자마자 설치한다.
    /// 자기 버전을 모르면(개발 빌드) 비교할 수 없으므로 설치하지 않는다.
    public func shouldInstallOnLaunch(location: AppLocation, appName: String, ownVersion: AppVersion?) -> Bool {
        guard case .elsewhere(_, readOnly: true) = location, let ownVersion else { return false }
        guard let installed = installedVersion(appName: appName) else { return true }
        return installed <= ownVersion
    }
}

/// 설치하고 다시 열 때 남기는 표시. 다시 열린 앱이 완료 안내를 보이고 설치에 쓴 볼륨을 꺼내는 데 쓴다.
public struct InstallNotice: Equatable, Sendable {
    /// 설치에 쓴 볼륨(DMG)의 마운트 지점. 쓰기 가능한 곳에서 옮겼거나 원래 경로를 모르면 nil.
    public let volumePath: String?

    public init(volumePath: String?) {
        self.volumePath = volumePath
    }
}

public enum InstallNoticeStore {
    static let key = "GuraInstallNotice"

    public static func save(_ notice: InstallNotice, to defaults: UserDefaults) {
        var value: [String: String] = [:]
        if let path = notice.volumePath { value["volumePath"] = path }
        defaults.set(value, forKey: key)
    }

    /// 표시를 읽고 지운다. 완료 안내는 한 번만 보인다.
    public static func take(from defaults: UserDefaults) -> InstallNotice? {
        guard let value = defaults.dictionary(forKey: key) else { return nil }
        defaults.removeObject(forKey: key)
        return InstallNotice(volumePath: value["volumePath"] as? String)
    }
}
