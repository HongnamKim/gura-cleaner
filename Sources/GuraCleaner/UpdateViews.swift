import SwiftUI
import GuraCleanerCore

private extension UpdateModel.State {
    var release: LatestRelease? {
        switch self {
        case .idle: return nil
        case .available(let release), .downloading(let release), .failed(let release, _): return release
        }
    }
}

/// 새 버전이 있을 때 머리글에 보이는 버튼. 누르면 업데이트 시트를 연다.
struct UpdateButton: View {
    @ObservedObject var updateModel: UpdateModel
    @ObservedObject var model: AppModel
    @State private var showingSheet = false

    var body: some View {
        if let release = updateModel.state.release {
            let title = "업데이트 \(release.version)"
            Button(title) { showingSheet = true }
                .disabled(model.isBusy)
                .sheet(isPresented: $showingSheet) {
                    UpdateSheet(updateModel: updateModel, model: model)
                }
        }
    }
}

struct UpdateSheet: View {
    @ObservedObject var updateModel: UpdateModel
    @ObservedObject var model: AppModel
    @Environment(\.dismiss) private var dismiss

    private var isDownloading: Bool {
        if case .downloading = updateModel.state { return true }
        return false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("새 버전이 있습니다").font(.headline)
            if let release = updateModel.state.release {
                if let current = updateModel.currentVersion {
                    Text(verbatim: "\(current) → \(release.version)").foregroundStyle(.secondary)
                }
                ScrollView {
                    Text(verbatim: release.notes)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 240)
            }
            footer
        }
        .padding()
        .frame(width: 440)
        .interactiveDismissDisabled(isDownloading)
    }

    @ViewBuilder private var footer: some View {
        switch updateModel.state {
        case .idle:
            EmptyView()
        case .available:
            HStack {
                Spacer()
                Button("나중에") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("업데이트") { Task { await updateModel.installUpdate() } }
                    .disabled(model.isBusy)
            }
        case .downloading:
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("내려받는 중…")
            }
        case .failed(_, let message):
            Text(message)
            HStack {
                Spacer()
                Button("닫기") {
                    updateModel.dismissFailure()
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
            }
        }
    }
}

/// 응용 프로그램 폴더 밖에서 실행될 때 머리글 아래에 보이는 안내 줄.
struct MoveBanner: View {
    @ObservedObject var model: AppModel
    let location: AppLocation
    @State private var failed: Bool

    init(model: AppModel, location: AppLocation, failed: Bool = false) {
        self.model = model
        self.location = location
        _failed = State(initialValue: failed)
    }

    var body: some View {
        HStack {
            Text(failed ? "옮기지 못했습니다. Finder에서 직접 옮겨 주세요" : "응용 프로그램 폴더로 옮겨야 업데이트할 수 있습니다.")
            Spacer()
            if !failed {
                Button("옮기기") { move() }
                    .disabled(model.isBusy)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 6))
        .padding([.horizontal, .bottom])
    }

    private func move() {
        do {
            let destination = try AppMover().moveToApplications(bundleURL: Bundle.main.bundleURL, location: location)
            InstallNoticeStore.save(InstallNotice(volumePath: installVolumePath(for: location)), to: .standard)
            relaunch(at: destination)
        } catch {
            failed = true
        }
    }
}

/// 방금 설치하고 다시 열렸을 때 머리글 아래에 한 번 보이는 완료 줄.
/// 설치에 쓴 DMG 디스크는 알아서 꺼내고, 원하면 받은 DMG 파일을 휴지통으로 옮긴다.
struct InstallDoneBanner: View {
    let notice: InstallNotice
    @State private var visible = true
    @State private var imageFile: URL?
    @State private var message = "설치가 끝났습니다. 다음부터는 응용 프로그램 폴더나 Launchpad에서 여세요."

    var body: some View {
        if visible {
            HStack {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                Text(message)
                Spacer()
                if imageFile != nil {
                    Button("설치 파일 휴지통으로") { trash() }
                }
                Button("닫기") { visible = false }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 6))
            .padding([.horizontal, .bottom])
            .task { await ejectInstallVolume() }
        }
    }

    /// 꺼낸 뒤에는 hdiutil이 원본 파일을 알려 주지 않으므로 먼저 찾아 둔다.
    /// 다운로드 폴더 권한 창을 띄우지 않도록 여기서는 원본 파일을 건드리지 않는다.
    private func ejectInstallVolume() async {
        guard let mountPoint = notice.volumePath else { return }
        let file = await Task.detached { () -> URL? in
            let image = DiskImage()
            let file = image.imageFile(mountPoint: mountPoint)
            image.detach(mountPoint: mountPoint)
            return file
        }.value
        imageFile = file
    }

    private func trash() {
        guard let file = imageFile else { return }
        do {
            try FileManager.default.trashItem(at: file, resultingItemURL: nil)
            message = "설치가 끝났습니다. 설치 파일은 휴지통으로 옮겼습니다."
        } catch {
            message = "설치 파일을 휴지통으로 옮기지 못했습니다."
        }
        imageFile = nil
    }
}
