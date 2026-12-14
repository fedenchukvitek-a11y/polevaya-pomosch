import SwiftUI

struct BlockView: View {
    let block: Block

    var body: some View {
        switch block.kind {
        case .heading:
            Text(block.text ?? "")
                .font(.title3.weight(.bold))
                .padding(.top, 4)

        case .paragraph:
            Text(block.text ?? "")
                .font(.body)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

        case .bullets:
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array((block.items ?? []).enumerated()), id: \.offset) { _, item in
                    BulletRow(text: item)
                }
            }

        case .numbered:
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array((block.items ?? []).enumerated()), id: \.offset) { index, item in
                    NumberRow(number: index + 1, text: item)
                }
            }

        case .warning:
            Callout(kind: .warning, text: block.text ?? "")

        case .note:
            Callout(kind: .note, text: block.text ?? "")

        case .checklist:
            checklist

        case .illustration:
            IllustrationCard(id: block.illustration ?? "", caption: block.caption)
        }
    }

    private var checklist: some View {
        let items = block.items ?? []
        return Card(padding: 12) {
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.square")
                            .font(.subheadline)
                            .foregroundStyle(Theme.accent)
                        Text(item)
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 9)

                    if index < items.count - 1 {
                        Divider()
                    }
                }
            }
        }
    }
}
