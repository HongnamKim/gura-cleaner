import SwiftUI
import GuraCleanerCore

struct ConfirmSheet: View {
    @ObservedObject var model: AppModel
    let home: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("선택한 프로그램을 제거할까요?").font(.headline)
            Text("아래 항목을 지웁니다. 지운 항목은 되돌릴 수 없습니다.")
            List {
                ForEach(model.selectedResults) { result in
                    Section(result.program.name) {
                        ForEach(result.items.indices, id: \.self) { index in
                            Text(result.items[index].displayText(home: home))
                        }
                    }
                }
            }
            if model.trustPromptCount > 0 {
                Text("인증서 신뢰 설정을 지우려고 macOS 확인 창이 먼저 \(model.trustPromptCount)번 뜹니다.")
            }
            Text("다음 단계에서 macOS 관리자 비밀번호를 묻습니다.")
            HStack {
                Spacer()
                Button("취소") { model.cancelConfirmation() }
                    .keyboardShortcut(.cancelAction)
                Button("제거") { Task { await model.confirmRemoval() } }
                    .disabled(model.isBusy)
            }
        }
        .padding()
        .frame(minWidth: 480, minHeight: 400)
    }
}
