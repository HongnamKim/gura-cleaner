import AppKit
import SwiftUI
import GuraCleanerCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    /// 창이 나타날 때 넣는다. 제거 중에는 ⌘Q·로그아웃 등으로 앱을 끝내지 않는다.
    var model: AppModel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // `swift run`으로 실행하면 번들이 없어 Dock과 메뉴 막대가 나타나지 않으므로 직접 설정한다.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        model?.canQuit == false ? .terminateCancel : .terminateNow
    }
}

@main
struct GuraCleanerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model: AppModel

    private let title = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "GuraCleaner (dev)"
    private let home: String

    init() {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let uid = getuid()
        let scanner = GuraCleanerCore.Scanner(
            home: home, fileSystem: LocalFileSystem(), processes: LibprocProcessLister(),
            launchd: LaunchctlProbe(uid: uid), certificates: SecurityCLICertificateSource(home: home),
            receipts: PkgutilReceiptSource())
        let service = RemovalService(
            planner: RemovalPlanner(home: home, uid: uid), rescan: { scanner.scan($0) },
            trustEditor: SecurityTrustSettingsEditor(), adminRunner: AdminAppleScriptRunner(),
            userRunner: UserShellRunner())
        self.home = home
        _model = StateObject(wrappedValue: AppModel(
            scan: { await Task.detached { scanner.scan(Catalog.programs) }.value },
            remove: { try await service.remove($0) }))
    }

    var body: some Scene {
        Window(title, id: "main") {
            ContentView(model: model, title: title, home: home)
                .frame(minWidth: 560, minHeight: 480)
                .onAppear { appDelegate.model = model }
                .task { await model.rescan() }
        }
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("구라청소기에 관하여") {
                    NSApp.orderFrontStandardAboutPanel(options: [
                        .credits: NSAttributedString(string: "구라제거기에 대한 오마주이며 원작자(BLUEnLIVE)와 무관합니다.\nhttps://github.com/HongnamKim/gura-cleaner"),
                    ])
                }
            }
            // 창을 하나만 둔다. 새 창이 열리면 그 창도 검사를 시작해 진행 중인 검사·제거와 겹친다.
            CommandGroup(replacing: .newItem) {}
        }
    }
}
