import Foundation
import Testing
@testable import GuraCleanerCore

private let fixture: String = {
    let url = Bundle.module.url(forResource: "hdiutil-info", withExtension: "plist", subdirectory: "Fixtures")!
    return try! String(contentsOf: url, encoding: .utf8)
}()

/// 가짜 명령: 받은 인자를 적어 두고 정해 둔 결과를 돌려준다.
private final class FakeRun: @unchecked Sendable {
    private let lock = NSLock()
    private var _calls: [(String, [String])] = []
    let result: (status: Int32, stdout: String, stderr: String)

    init(status: Int32 = 0, stdout: String = fixture) {
        result = (status, stdout, "")
    }

    var calls: [(String, [String])] { lock.withLock { _calls } }

    var image: DiskImage {
        DiskImage(run: { executable, arguments in
            self.lock.withLock { self._calls.append((executable, arguments)) }
            return self.result
        })
    }
}

struct DiskImageTests {
    @Test func picksImageByMountPoint() {
        let image = FakeRun().image
        let expected = URL(fileURLWithPath: "/Users/tester/Downloads/GuraCleaner-0.8.1.dmg")
        #expect(image.imageFile(mountPoint: "/Volumes/구라청소기") == expected)
        #expect(image.imageFile(mountPoint: "/Volumes/구라청소기/") == expected)
    }

    @Test func unknownMountPointIsNil() {
        #expect(FakeRun().image.imageFile(mountPoint: "/Volumes/없음") == nil)
    }

    @Test func nonDmgImageIsNil() {
        let sparse = fixture.replacingOccurrences(of: "GuraCleaner-0.8.1.dmg", with: "GuraCleaner-0.8.1.sparseimage")
        #expect(FakeRun(stdout: sparse).image.imageFile(mountPoint: "/Volumes/구라청소기") == nil)
    }

    @Test func commandFailureIsNil() {
        #expect(FakeRun(status: 1).image.imageFile(mountPoint: "/Volumes/구라청소기") == nil)
        #expect(FakeRun(stdout: "not a plist").image.imageFile(mountPoint: "/Volumes/구라청소기") == nil)
    }

    @Test func imageFileRunsHdiutilInfo() {
        let run = FakeRun()
        _ = run.image.imageFile(mountPoint: "/Volumes/구라청소기")
        #expect(run.calls.count == 1)
        #expect(run.calls.first?.0 == "/usr/bin/hdiutil")
        #expect(run.calls.first?.1 == ["info", "-plist"])
    }

    @Test func detachRunsHdiutilDetach() {
        let ok = FakeRun(stdout: "")
        #expect(ok.image.detach(mountPoint: "/Volumes/구라청소기"))
        #expect(ok.calls.first?.0 == "/usr/bin/hdiutil")
        #expect(ok.calls.first?.1 == ["detach", "/Volumes/구라청소기"])
        #expect(!FakeRun(status: 1, stdout: "").image.detach(mountPoint: "/Volumes/구라청소기"))
    }
}
