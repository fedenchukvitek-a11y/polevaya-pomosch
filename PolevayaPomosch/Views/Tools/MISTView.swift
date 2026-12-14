import SwiftUI

struct MISTView: View {
    @State private var mechanism = ""
    @State private var injuries = ""
    @State private var signs = ""
    @State private var treatment = ""

    var body: some View {
        Form {
            Section {
                TextField("Например: ДТП, 14:20", text: $mechanism, axis: .vertical)
                    .lineLimit(1...3)
            } header: {
                Text("M — механизм и время")
            } footer: {
                Text("Что произошло и когда.")
            }

            Section("I — повреждения") {
                TextField("Например: рана бедра, жгут", text: $injuries, axis: .vertical)
                    .lineLimit(1...3)
            }

            Section("S — признаки") {
                TextField("Дыхание, пульс, сознание", text: $signs, axis: .vertical)
                    .lineLimit(1...3)
            }

            Section("T — оказанная помощь") {
                TextField("Что сделано и во сколько", text: $treatment, axis: .vertical)
                    .lineLimit(1...3)
            }

            Section {
                ShareLink(item: summary) {
                    Label("Отправить карточку", systemImage: "square.and.arrow.up")
                }
            } footer: {
                Text("Карточка формируется из заполненных полей. Пустые поля помечаются прочерком.")
            }
        }
        .navigationTitle("Карточка MIST")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var summary: String {
        """
        ПЕРЕДАЧА ПОСТРАДАВШЕГО (MIST)

        M — механизм и время: \(value(mechanism))
        I — повреждения: \(value(injuries))
        S — признаки: \(value(signs))
        T — помощь и время: \(value(treatment))

        Подготовлено в приложении «Полевая помощь».
        """
    }

    private func value(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "—" : trimmed
    }
}
