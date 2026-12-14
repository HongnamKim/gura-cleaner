import Testing
import Foundation
@testable import HoaxCleanerCore

private func releaseJSON(_ tag: String) -> Data {
    let v = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
    let json = """
    {"tag_name":"\(tag)","body":"notes","assets":[
    {"name":"GuraCleaner-\(v).zip","browser_download_url":"https://github.com/x/GuraCleaner-\(v).zip"},
    {"name":"GuraCleaner-\(v).zip.sig","browser_download_url":"https://github.com/x/GuraCleaner-\(v).zip.sig"}]}
    """
    return Data(json.utf8)
}

private final class FakeHTTP: UpdateHTTP, @unchecked Sendable {
    var dataResult: Result<(Data, Int), Error> = .success((Data(), 200))
    var downloadError: Error?
    var dataCalls: [(URL, String)] = []
    var downloadCalls: [URL] = []
    var downloadAgents: [String] = []
    var downloaded: [URL] = []

    func data(from url: URL, userAgent: String) async throws -> (Data, Int) {
        dataCalls.append((url, userAgent))
        return try dataResult.get()
    }
    func download(from url: URL, userAgent: String) async throws -> URL {
        downloadCalls.append(url)
        downloadAgents.append(userAgent)
        if let downloadError { throw downloadError }
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("fake-dl-\(UUID().uuidString)")
        try Data((url.lastPathComponent).utf8).write(to: file)
        downloaded.append(file)
        return file
    }
}

private struct Boom: Error {}

@MainActor
private func makeModel(_ http: FakeHTTP, repository: String? = "HongnamKim/gura-cleaner",
                       install: @escaping @Sendable (URL, URL, AppVersion) throws -> Void = { _, _, _ in },
                       relaunch: @escaping @MainActor () -> Void = {}) -> UpdateModel {
    UpdateModel(repository: repository, currentVersion: AppVersion("0.1.0"), http: http, install: install, relaunch: relaunch)
}

@MainActor
private func availableModel(_ http: FakeHTTP, install: @escaping @Sendable (URL, URL, AppVersion) throws -> Void = { _, _, _ in },
                            relaunch: @escaping @MainActor () -> Void = {}) async -> UpdateModel {
    http.dataResult = .success((releaseJSON("0.2.0"), 200))
    let model = makeModel(http, install: install, relaunch: relaunch)
    await model.check()
    return model
}

@MainActor
struct UpdateModelTests {
    @Test func checkFindsNewerRelease() async {
        let http = FakeHTTP()
        let model = await availableModel(http)
        guard case .available(let r) = model.state else { Issue.record("not available"); return }
        #expect(r.version == AppVersion("0.2.0"))
        #expect(http.dataCalls.count == 1)
        #expect(http.dataCalls[0].0.absoluteString == "https://api.github.com/repos/HongnamKim/gura-cleaner/releases/latest")
        #expect(http.dataCalls[0].1 == "GuraCleaner")
    }

    @Test func checkFailureStaysIdle() async {
        let cases: [Result<(Data, Int), Error>] = [
            .success((releaseJSON("0.2.0"), 403)),
            .success((Data("{bad".utf8), 200)),
            .failure(Boom()),
            .success((releaseJSON("0.1.0"), 200)),
        ]
        for c in cases {
            let http = FakeHTTP()
            http.dataResult = c
            let model = makeModel(http)
            await model.check()
            #expect(model.state == .idle)
        }
    }

    @Test func noRepositoryNoRequest() async {
        let http = FakeHTTP()
        let model = makeModel(http, repository: nil)
        await model.check()
        #expect(model.state == .idle)
        #expect(http.dataCalls.isEmpty)
    }

    @Test func installSuccessRelaunches() async {
        let http = FakeHTTP()
        let seen = Box<[(URL, URL, AppVersion, Data, Data)]>()
        let relaunches = Box(0)
        let folderGone = Box<Bool?>(nil)
        let model = await availableModel(http, install: { zip, sig, v in
            seen.value.append((zip, sig, v, (try? Data(contentsOf: zip)) ?? Data(), (try? Data(contentsOf: sig)) ?? Data()))
        }, relaunch: {
            if let z = seen.value.first?.0 { folderGone.value = !FileManager.default.fileExists(atPath: z.deletingLastPathComponent().path) }
            relaunches.value += 1
        })
        await model.installUpdate()
        #expect(seen.value.count == 1)
        #expect(seen.value[0].2 == AppVersion("0.2.0"))
        #expect(seen.value[0].3 == Data("GuraCleaner-0.2.0.zip".utf8))
        #expect(seen.value[0].4 == Data("GuraCleaner-0.2.0.zip.sig".utf8))
        #expect(seen.value[0].0.lastPathComponent == "GuraCleaner-0.2.0.zip")
        #expect(seen.value[0].1.lastPathComponent == "GuraCleaner-0.2.0.zip.sig")
        #expect(http.downloadAgents == ["GuraCleaner", "GuraCleaner"])
        #expect(relaunches.value == 1)
        #expect(folderGone.value == true)
        #expect(!FileManager.default.fileExists(atPath: seen.value[0].0.deletingLastPathComponent().path))
        for f in http.downloaded { #expect(!FileManager.default.fileExists(atPath: f.path)) }
    }

    @Test func installErrorShowsReason() async {
        let http = FakeHTTP()
        let relaunches = Box(0)
        let dir = Box<URL?>(nil)
        let model = await availableModel(http, install: { zip, _, _ in
            dir.value = zip.deletingLastPathComponent()
            throw UpdateError.badSignature
        }, relaunch: { relaunches.value += 1 })
        await model.installUpdate()
        guard case .failed(_, let msg) = model.state else { Issue.record("not failed"); return }
        #expect(msg == "업데이트하지 못했습니다: 서명이 맞지 않습니다")
        #expect(relaunches.value == 0)
        #expect(!FileManager.default.fileExists(atPath: dir.value!.path))
    }

    @Test func unknownInstallErrorBecomesFailed() async {
        let http = FakeHTTP()
        let model = await availableModel(http, install: { _, _, _ in throw Boom() })
        await model.installUpdate()
        guard case .failed(_, let msg) = model.state else { Issue.record("not failed"); return }
        #expect(msg == "업데이트하지 못했습니다: Boom()")
    }

    @Test func downloadErrorShowsReason() async {
        let http = FakeHTTP()
        let installs = Box(0)
        let model = await availableModel(http, install: { _, _, _ in installs.value += 1 })
        http.downloadError = Boom()
        await model.installUpdate()
        guard case .failed(_, let msg) = model.state else { Issue.record("not failed"); return }
        #expect(msg == "업데이트하지 못했습니다: 내려받지 못했습니다")
        #expect(installs.value == 0)
    }

    @Test func dismissFailureReturnsToAvailable() async {
        let http = FakeHTTP()
        let model = await availableModel(http, install: { _, _, _ in throw UpdateError.notWritable })
        await model.installUpdate()
        model.dismissFailure()
        guard case .available(let r) = model.state else { Issue.record("not available"); return }
        #expect(r.version == AppVersion("0.2.0"))
    }

    @Test func installIgnoredWhenIdle() async {
        let http = FakeHTTP()
        let model = makeModel(http)
        await model.installUpdate()
        #expect(model.state == .idle)
        #expect(http.downloadCalls.isEmpty)
        #expect(http.dataCalls.isEmpty)
    }

    @Test func urlSessionHTTPRejectsNonHTTPS() async {
        let http = URLSessionUpdateHTTP()
        let url = URL(string: "http://example.com/x")!
        await #expect(throws: URLError.self) { _ = try await http.data(from: url, userAgent: "t") }
        await #expect(throws: URLError.self) { _ = try await http.download(from: url, userAgent: "t") }
    }
}
