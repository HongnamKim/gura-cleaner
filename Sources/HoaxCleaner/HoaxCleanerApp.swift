import AppKit
import SwiftUI
import HoaxCleanerCore

/// DMG에서 켜져 응용 프로그램 폴더에 설치했으면 그 앱의 위치. 있으면 창은 검사를 시작하지 않고 곧바로 그 앱으로 다시 연다.
@MainActor var pendingRelaunch: URL?

final class AppDelegate: NSObject, NSApplicationDelegate {
    /// 창이 나타날 때 넣는다. 제거 중에는 ⌘Q·로그아웃 등으로 앱을 끝내지 않는다.
    var model: AppModel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // `swift run`으로 실행하면 번들이 없어 Dock과 메뉴 막대가 나타나지 않으므로 직접 설정한다.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        if let pendingRelaunch { relaunch(at: pendingRelaunch) }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        model?.canQuit == false ? .terminateCancel : .terminateNow
    }
}

@main
struct HoaxCleanerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model: AppModel
    @StateObject private var updateModel: UpdateModel

    private let title = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "HoaxCleaner (dev)"
    private let home: String
    private let location: AppLocation
    /// DMG에서 켜져 자동으로 설치하려다 실패했는지. 안내 줄이 처음부터 "옮기지 못했습니다"로 보인다.
    private let moveFailed: Bool
    /// 방금 설치하고 다시 열렸을 때의 표시. 완료 줄을 한 번 보인다.
    private let installNotice: InstallNotice?

    init() {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let uid = getuid()
        let scanner = HoaxCleanerCore.Scanner(
            home: home, fileSystem: LocalFileSystem(), processes: LibprocProcessLister(),
            launchd: LaunchctlProbe(uid: uid), certificates: SecurityCLICertificateSource(home: home),
            receipts: PkgutilReceiptSource(), firewall: SocketFilterFirewallSource(),
            proxy: SystemConfigurationProxySource())
        let service = RemovalService(
            planner: RemovalPlanner(home: home, uid: uid), rescan: { scanner.scan($0) },
            trustEditor: SecurityTrustSettingsEditor(), adminRunner: AdminAppleScriptRunner(),
            userRunner: UserShellRunner())
        self.home = home
        _model = StateObject(wrappedValue: AppModel(
            scan: { await Task.detached { scanner.scan(Catalog.programs) }.value },
            remove: { try await service.remove($0) }))

        let bundleURL = Bundle.main.bundleURL
        let version = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String).flatMap(AppVersion.init)
        let bundleID = Bundle.main.object(forInfoDictionaryKey: "CFBundleIdentifier") as? String
        let translocated = translocation(of: bundleURL)
        let location = AppMover().location(bundleURL: bundleURL, isTranslocated: translocated.isTranslocated,
                                           originalURL: translocated.original)
        self.location = location
        var moveFailed = false
        var installNotice: InstallNotice?
        if AppMover().shouldInstallOnLaunch(location: location, appName: bundleURL.lastPathComponent, ownVersion: version) {
            do {
                let destination = try AppMover().moveToApplications(bundleURL: bundleURL, location: location)
                InstallNoticeStore.save(InstallNotice(volumePath: installVolumePath(for: location)), to: .standard)
                pendingRelaunch = destination
            } catch {
                moveFailed = true
            }
        } else if location == .applications {
            installNotice = InstallNoticeStore.take(from: .standard)
        }
        self.moveFailed = moveFailed
        self.installNotice = installNotice
        _updateModel = StateObject(wrappedValue: UpdateModel(
            repository: Bundle.main.object(forInfoDictionaryKey: "HoaxUpdateRepository") as? String,
            currentVersion: version, http: URLSessionUpdateHTTP(),
            install: { zip, signature, newVersion in
                // 번들 정보가 없으면 지금 앱을 확인할 수 없으므로 받은 파일을 쓰지 않는다.
                guard let version, let bundleID else { throw UpdateError.invalidPackage }
                try UpdateInstaller(publicKey: UpdateKeys.publicKey, currentApp: bundleURL, bundleID: bundleID,
                                    currentVersion: version)
                    .install(zip: zip, signature: signature, version: newVersion)
            },
            relaunch: { relaunch(at: bundleURL) }))
    }

    var body: some Scene {
        Window(title, id: "main") {
            if pendingRelaunch != nil {
                ProgressView("응용 프로그램 폴더에 설치하는 중…")
                    .frame(minWidth: 560, minHeight: 480)
            } else {
                ContentView(model: model, updateModel: updateModel, location: location, moveFailed: moveFailed,
                            installNotice: installNotice, title: title, home: home)
                    .frame(minWidth: 560, minHeight: 480)
                    .onAppear { appDelegate.model = model }
                    .task { await model.rescan() }
                    // 검사와 따로 돈다. 응용 프로그램 폴더에 있을 때만 최신 버전을 확인한다.
                    .task { if location == .applications { await updateModel.check() } }
            }
        }
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("구라청소기에 관하여") {
                    NSApp.orderFrontStandardAboutPanel(options: [
                        .credits: NSAttributedString(string: "구라제거기에 대한 오마주이며 원작자(BLUEnLIVE)와 무관합니다.\nhttps://github.com/HongnamKim/hoax-cleaner"),
                    ])
                }
            }
            // 창을 하나만 둔다. 새 창이 열리면 그 창도 검사를 시작해 진행 중인 검사·제거와 겹친다.
            CommandGroup(replacing: .newItem) {}
        }
    }
}
