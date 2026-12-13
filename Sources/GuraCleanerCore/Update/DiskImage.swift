import Foundation

/// 설치에 쓴 디스크 이미지(DMG)를 찾고 꺼낸다. 명령은 셸을 거치지 않고 인자로만 넘긴다.
public struct DiskImage: Sendable {
    let run: @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String)

    public init(run: @escaping @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String) = { CommandRunner.run($0, $1) }) {
        self.run = run
    }

    /// mountPoint에 연결된 디스크 이미지의 원본 파일. 확장자가 .dmg가 아니거나 찾지 못하면 nil.
    public func imageFile(mountPoint: String) -> URL? {
        let result = run("/usr/bin/hdiutil", ["info", "-plist"])
        guard result.status == 0,
              let data = result.stdout.data(using: .utf8),
              let info = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let images = info["images"] as? [[String: Any]]
        else { return nil }
        let target = Self.trimmed(mountPoint)
        for image in images {
            let entities = image["system-entities"] as? [[String: Any]] ?? []
            guard entities.contains(where: { ($0["mount-point"] as? String).map(Self.trimmed) == target }) else { continue }
            guard let path = image["image-path"] as? String, path.lowercased().hasSuffix(".dmg") else { return nil }
            return URL(fileURLWithPath: path)
        }
        return nil
    }

    /// 볼륨을 꺼낸다. 쓰는 중이면 실패하도록 강제 옵션은 쓰지 않는다.
    @discardableResult
    public func detach(mountPoint: String) -> Bool {
        run("/usr/bin/hdiutil", ["detach", mountPoint]).status == 0
    }

    /// 설치에 쓴 DMG면 꺼내고 그 원본 파일을 돌려준다. 꺼낸 뒤에는 hdiutil이 원본을 알려 주지 않으므로 먼저 찾는다.
    /// USB처럼 디스크 이미지가 아닌 디스크는 꺼내지 않는다.
    public func ejectInstaller(mountPoint: String) -> URL? {
        guard let file = imageFile(mountPoint: mountPoint) else { return nil }
        detach(mountPoint: mountPoint)
        return file
    }

    private static func trimmed(_ path: String) -> String {
        var path = path
        while path.count > 1, path.hasSuffix("/") { path.removeLast() }
        return path
    }
}
