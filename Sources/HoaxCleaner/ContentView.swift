import SwiftUI
import HoaxCleanerCore

extension AppModel {
    /// 검사나 제거가 진행 중인지. 모델에는 중복 실행을 막는 장치가 없으므로 화면의 버튼을 막는 데 쓴다.
    var isBusy: Bool { phase == .scanning || phase == .removing }
}

struct ContentView: View {
    @ObservedObject var model: AppModel
    @ObservedObject var updateModel: UpdateModel
    let location: AppLocation
    let moveFailed: Bool
    let installNotice: InstallNotice?
    let title: String
    let home: String

    var body: some View {
        VStack(spacing: 0) {
            header
            if case .elsewhere = location {
                MoveBanner(model: model, location: location, failed: moveFailed)
            } else if let installNotice {
                InstallDoneBanner(notice: installNotice)
            }
            Divider()
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: confirming) {
            ConfirmSheet(model: model, home: home)
        }
        .background(WindowCloseGuard(blocked: !model.canQuit))
    }

    /// 제거를 시작하면 단계가 `.removing`으로 바뀌어 시트가 닫히는데, 이때는 취소로 보지 않는다.
    private var confirming: Binding<Bool> {
        Binding(
            get: { model.phase == .confirming },
            set: { isPresented in
                if !isPresented && model.phase == .confirming { model.cancelConfirmation() }
            })
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title2).bold()
                Text("맥용 보안 프로그램 제거기").foregroundStyle(.secondary)
            }
            Spacer()
            if location == .applications {
                UpdateButton(updateModel: updateModel, model: model)
            }
            Button("다시 검사") { Task { await model.rescan() } }
                .disabled(model.isBusy)
        }
        .padding()
    }

    @ViewBuilder private var content: some View {
        switch model.phase {
        case .scanning:
            progress("검사하는 중…")
        case .removing:
            progress("제거하는 중…")
        case .ready, .confirming:
            if model.results.isEmpty {
                Text("설치된 보안 프로그램이 없습니다")
            } else {
                resultList
            }
        case .finished(let report):
            ResultView(model: model, report: report, home: home)
        case .failed(let message):
            VStack(spacing: 12) {
                Text(message)
                Button("다시 검사") { Task { await model.rescan() } }
                    .disabled(model.isBusy)
            }
            .padding()
        }
    }

    private var resultList: some View {
        VStack(spacing: 0) {
            Text("설치된 보안 프로그램 \(model.results.count)개를 찾았습니다")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            List(model.results) { result in
                ProgramRow(result: result, home: home, isSelected: selection(for: result.id))
            }
            Divider()
            HStack {
                Text("은행 업무 시 다시 설치될 수 있습니다").foregroundStyle(.secondary)
                Spacer()
                Button("선택한 프로그램 제거") { model.requestRemoval() }
                    .disabled(!model.canRemove || model.selectedResults.isEmpty)
            }
            .padding()
        }
    }

    private func selection(for id: String) -> Binding<Bool> {
        Binding(
            get: { model.selectedIDs.contains(id) },
            set: { isOn in
                if isOn { model.selectedIDs.insert(id) } else { model.selectedIDs.remove(id) }
            })
    }

    private func progress(_ text: String) -> some View {
        VStack(spacing: 12) {
            ProgressView()
            Text(text)
        }
    }
}

/// 제거 중에는 창의 닫기 단추와 ⌘W를 막는다. 마지막 창이 닫히면 앱이 끝나려 하고(그때는 앱 대리자가 막는다),
/// 창 없이 남은 앱에서 창을 다시 열면 검사가 진행 중인 제거와 겹친다.
private struct WindowCloseGuard: NSViewRepresentable {
    let blocked: Bool

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ nsView: NSView, context: Context) {
        if blocked { nsView.window?.styleMask.remove(.closable) } else { nsView.window?.styleMask.insert(.closable) }
    }
}
