import SwiftUI
import GuraCleanerCore

struct ResultView: View {
    @ObservedObject var model: AppModel
    let report: RemovalReport
    let home: String

    private var allRemoved: Bool { report.programs.allSatisfy { $0.failed.isEmpty } }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("제거 결과").font(.headline)
            if allRemoved {
                Text("모두 지웠습니다")
            }
            List {
                ForEach(report.programs) { program in
                    Section(program.program.name) {
                        Text("삭제됨 \(program.removed.count)개").bold()
                        ForEach(program.removed.indices, id: \.self) { index in
                            Text(program.removed[index].displayText(home: home))
                        }
                        Text("실패 \(program.failed.count)개").bold()
                        ForEach(program.failed.indices, id: \.self) { index in
                            let failed = program.failed[index]
                            Text(verbatim: "\(failed.item.displayText(home: home)) — \(failed.reason)")
                        }
                        if let notice = program.program.notice {
                            Label(notice, systemImage: "exclamationmark.triangle").foregroundStyle(.orange)
                        }
                    }
                }
            }
            HStack {
                Spacer()
                Button("확인") { Task { await model.finishAndRescan() } }
                    .disabled(model.isBusy)
            }
        }
        .padding()
    }
}
