import Foundation

public protocol UpdateHTTP: Sendable {
    /// (본문, 상태 코드)
    func data(from url: URL, userAgent: String) async throws -> (Data, Int)
    /// 호출자가 옮기거나 지우는 임시 파일
    func download(from url: URL, userAgent: String) async throws -> URL
}

public struct URLSessionUpdateHTTP: UpdateHTTP {
    public init() {}

    private func request(_ url: URL, userAgent: String, timeout: TimeInterval, json: Bool) throws -> URLRequest {
        guard url.scheme == "https" else { throw URLError(.unsupportedURL) }
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        if json { request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept") }
        return request
    }

    public func data(from url: URL, userAgent: String) async throws -> (Data, Int) {
        let (data, response) = try await URLSession.shared.data(for: request(url, userAgent: userAgent, timeout: 10, json: true))
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        return (data, http.statusCode)
    }

    public func download(from url: URL, userAgent: String) async throws -> URL {
        let (file, response) = try await URLSession.shared.download(for: request(url, userAgent: userAgent, timeout: 120, json: false))
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            try? FileManager.default.removeItem(at: file)
            throw URLError(.badServerResponse)
        }
        return file
    }
}

@MainActor
public final class UpdateModel: ObservableObject {
    public enum State: Equatable {
        case idle, available(LatestRelease), downloading(LatestRelease), failed(LatestRelease, String)
    }

    @Published public private(set) var state: State = .idle

    private let repository: String?
    public let currentVersion: AppVersion?
    private let http: any UpdateHTTP
    private let install: @Sendable (_ zip: URL, _ signature: URL, _ version: AppVersion) throws -> Void
    private let relaunch: @MainActor () -> Void

    public init(repository: String?, currentVersion: AppVersion?, http: any UpdateHTTP,
                install: @escaping @Sendable (_ zip: URL, _ signature: URL, _ version: AppVersion) throws -> Void,
                relaunch: @escaping @MainActor () -> Void) {
        self.repository = repository
        self.currentVersion = currentVersion
        self.http = http
        self.install = install
        self.relaunch = relaunch
    }

    public func check() async {
        guard let repository, let currentVersion,
              let url = ReleaseFeed.latestReleaseURL(repository: repository),
              let (data, status) = try? await http.data(from: url, userAgent: "GuraCleaner/\(currentVersion)"),
              status == 200,
              let release = ReleaseFeed.update(from: data, current: currentVersion)
        else { return }
        state = .available(release)
    }

    public func installUpdate() async {
        guard case .available(let release) = state else { return }
        state = .downloading(release)
        let fm = FileManager.default
        let folder = fm.temporaryDirectory.appendingPathComponent("gura-cleaner-update-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: folder) }
        do {
            let (zip, sig) = try await fetch(release, into: folder)
            let install = self.install
            let version = release.version
            try await Task.detached { try install(zip, sig, version) }.value
            try? fm.removeItem(at: folder)   // relaunch가 앱을 끝내므로 먼저 지운다
            relaunch()
        } catch {
            state = .failed(release, "업데이트하지 못했습니다: " + Self.reason(for: error))
        }
    }

    public func dismissFailure() {
        if case .failed(let release, _) = state { state = .available(release) }
    }

    private func fetch(_ release: LatestRelease, into folder: URL) async throws -> (zip: URL, sig: URL) {
        let fm = FileManager.default
        let agent = "GuraCleaner/\(currentVersion.map(String.init(describing:)) ?? "")"
        var temps: [URL] = []
        defer { for t in temps { try? fm.removeItem(at: t) } }
        do {
            try fm.createDirectory(at: folder, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            let name = "GuraCleaner-\(release.version).zip"
            var moved: [URL] = []
            for (source, fileName) in [(release.zipURL, name), (release.signatureURL, name + ".sig")] {
                let temp = try await http.download(from: source, userAgent: agent)
                temps.append(temp)
                let target = folder.appendingPathComponent(fileName)
                try fm.moveItem(at: temp, to: target)
                moved.append(target)
            }
            return (moved[0], moved[1])
        } catch {
            throw UpdateError.downloadFailed
        }
    }

    private static func reason(for error: Error) -> String {
        if let e = error as? UpdateError { return e.reason }
        return UpdateError.failed(String(describing: error)).reason
    }
}
