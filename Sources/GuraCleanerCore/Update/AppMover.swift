import Foundation

public enum AppLocation: Equatable, Sendable {
    case notBundle
    case applications
    case elsewhere(original: URL?, readOnly: Bool)
}

public struct AppMover: Sendable {
    let applicationsDirectory: URL
    let trash: @Sendable (URL) throws -> Void
    let run: @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String)

    public init(applicationsDirectory: URL = URL(fileURLWithPath: "/Applications"),
                trash: @escaping @Sendable (URL) throws -> Void = { try FileManager.default.trashItem(at: $0, resultingItemURL: nil) },
                run: @escaping @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String) = { CommandRunner.run($0, $1) }) {
        self.applicationsDirectory = applicationsDirectory
        self.trash = trash
        self.run = run
    }

    public func location(bundleURL: URL, isTranslocated: Bool, originalURL: URL?) -> AppLocation {
        guard bundleURL.pathExtension == "app" else { return .notBundle }
        if !isTranslocated, Self.normalized(bundleURL.deletingLastPathComponent()) == Self.normalized(applicationsDirectory) {
            return .applications
        }
        let original = isTranslocated ? originalURL : bundleURL
        let readOnly = original.map { !FileManager.default.isWritableFile(atPath: $0.deletingLastPathComponent().path) } ?? true
        return .elsewhere(original: original, readOnly: readOnly)
    }

    /// bundleURL을 applicationsDirectory/<같은 이름>으로 복사하고 새 위치를 돌려준다.
    /// 실패하면 던진다. 원본은 그대로지만, 마지막 이름 바꾸기에서 실패하면 기존 앱은 이미 휴지통에 가 있을 수 있다.
    public func moveToApplications(bundleURL: URL, location: AppLocation) throws -> URL {
        let fm = FileManager.default
        let name = bundleURL.lastPathComponent
        let destination = applicationsDirectory.appendingPathComponent(name)
        let temp = applicationsDirectory.appendingPathComponent(".\(name).moving-\(UUID().uuidString)")
        do {
            try fm.copyItem(at: bundleURL, to: temp)
            // 일부 파일에 속성이 없어도 되므로 종료 상태는 무시한다.
            _ = run("/usr/bin/xattr", ["-dr", "com.apple.quarantine", temp.path])
            if fm.fileExists(atPath: destination.path) { try trash(destination) }
            try fm.moveItem(at: temp, to: destination)
        } catch {
            try? fm.removeItem(at: temp)
            throw error
        }
        if case .elsewhere(let original?, readOnly: false) = location,
           Self.normalized(original) != Self.normalized(destination) {
            try? trash(original)
        }
        return destination
    }

    private static func normalized(_ url: URL) -> URL {
        url.resolvingSymlinksInPath().standardizedFileURL
    }
}
