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
            DisclosureGroup(isExpanded: $isExpanded) {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(result.items.indices, id: \.self) { index in
                        Text(result.items[index].displayText(home: home)).font(.callout)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(result.program.name).bold()
                        Text(result.program.vendor).foregroundStyle(.secondary)
                        Spacer()
                        Text("흔적 \(result.items.count)개").foregroundStyle(.secondary)
                    }
                    Text(result.program.summary).font(.callout).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}
