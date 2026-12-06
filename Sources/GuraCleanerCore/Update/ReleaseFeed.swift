import Foundation

public struct LatestRelease: Equatable, Sendable {
    public let version: AppVersion
    public let notes: String
    public let zipURL: URL
    public let signatureURL: URL
}

/// GitHub "최신 릴리스" 응답을 해석한다. 자산 이름과 https 주소가 맞지 않으면 nil이다.
public enum ReleaseFeed {
    public static func latestReleaseURL(repository: String) -> URL? {
        guard repository.wholeMatch(of: #/[A-Za-z0-9-]+\/[A-Za-z0-9._-]+/#) != nil else { return nil }
        return URL(string: "https://api.github.com/repos/\(repository)/releases/latest")
    }

    private struct Response: Decodable {
        struct Asset: Decodable { let name: String; let browser_download_url: String }
        let tag_name: String
        let body: String?
        let assets: [Asset]
    }

    public static func parse(_ data: Data) -> LatestRelease? {
        guard let response = try? JSONDecoder().decode(Response.self, from: data),
              let version = AppVersion(response.tag_name) else { return nil }
        func assetURL(_ name: String) -> URL? {
            guard let asset = response.assets.first(where: { $0.name == name }),
                  let url = URL(string: asset.browser_download_url), url.scheme == "https" else { return nil }
            return url
        }
        let base = "GuraCleaner-\(version).zip"
        guard let zip = assetURL(base), let sig = assetURL(base + ".sig") else { return nil }
        return LatestRelease(version: version, notes: response.body ?? "", zipURL: zip, signatureURL: sig)
    }

    /// 현재 버전보다 새 릴리스일 때만 돌려준다.
    public static func update(from data: Data, current: AppVersion) -> LatestRelease? {
        guard let release = parse(data), release.version > current else { return nil }
        return release
    }
}
