import SwiftUI
import GuraCleanerCore

struct ProgramRow: View {
    let result: ScanResult
    let home: String
    @Binding var isSelected: Bool
    @State private var isExpanded = false

    var body: some View {
        HStack(alignment: .top) {
            Toggle("", isOn: $isSelected)
                .toggleStyle(.checkbox)
                .labelsHidden()
            Button {
                isExpanded.toggle()
            } label: {
                Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                    .frame(width: 12)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(isExpanded ? "접기" : "펼치기")
            VStack(alignment: .leading, spacing: 4) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(result.program.name).bold()
                        Text(result.program.vendor).foregroundStyle(.secondary)
                        Spacer()
                        Text("흔적 \(result.items.count)개").foregroundStyle(.secondary)
                    }
                    Text(result.program.summary).font(.callout).foregroundStyle(.secondary)
                    if let notice = result.program.notice {
                        Label(notice, systemImage: "exclamationmark.triangle").font(.callout).foregroundStyle(.orange)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { isExpanded.toggle() }
                if isExpanded {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(result.items.indices, id: \.self) { index in
                            Text(result.items[index].displayText(home: home)).font(.callout)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }
}
