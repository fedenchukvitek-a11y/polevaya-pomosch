import SwiftUI

struct IFAKView: View {
    @State private var checked: Set<String> = []

    private let items = [
        "Турникет (жгут) — минимум один",
        "Гемостатическое средство",
        "Окклюзионная наклейка или герметичная повязка",
        "Бинты и давящая повязка",
        "Ножницы",
        "Термоодеяло",
        "Перчатки и защитные очки",
        "Маркер и карточка для записи времени",
        "Пластырь и антисептик",
        "Фонарь"
    ]

    private var progress: Double {
        guard !items.isEmpty else { return 0 }
        return Double(checked.count) / Double(items.count)
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    ProgressRing(progress: progress, size: 44, lineWidth: 5, tint: Theme.success)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Проверено \(checked.count) из \(items.count)")
                            .font(.subheadline.weight(.semibold))
                        Text("Отметьте, что есть в наличии")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 4)
            }

            Section("Комплектация") {
                ForEach(items, id: \.self) { item in
                    Button {
                        toggle(item)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: checked.contains(item) ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(checked.contains(item) ? Theme.success : Color.secondary)
                            Text(item)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 2)
                    }
                    .buttonStyle(.plain)
                }
            }

            Section {
                Button("Снять все отметки") {
                    checked.removeAll()
                }
                .disabled(checked.isEmpty)
            } footer: {
                Text("Состав зависит от задачи и уровня подготовки. Проверяйте сроки годности и целостность упаковки. Отметки не сохраняются между запусками.")
            }
        }
        .navigationTitle("Аптечка")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggle(_ item: String) {
        if checked.contains(item) {
            checked.remove(item)
        } else {
            checked.insert(item)
        }
    }
}
