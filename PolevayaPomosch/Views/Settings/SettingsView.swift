import SwiftUI

struct SettingsView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var showResetDialog = false

    var body: some View {
        Form {
            Section("Отображение") {
                Picker("Размер текста", selection: textScaleBinding) {
                    Text("Мелкий").tag(0.9)
                    Text("Обычный").tag(1.0)
                    Text("Крупный").tag(1.15)
                    Text("Очень крупный").tag(1.3)
                }
                .pickerStyle(.segmented)
            }

            Section("Прогресс") {
                LabeledContent(
                    "Изучено уроков",
                    value: "\(store.progress.completedLessons.count) из \(store.content.totalLessons)"
                )
                if let best = store.progress.quizBestPercent {
                    LabeledContent("Лучший результат", value: "\(best)%")
                }
                Button("Сбросить прогресс", role: .destructive) {
                    showResetDialog = true
                }
            }

            Section("Справка") {
                NavigationLink("Источники и дисклеймер") {
                    AboutView()
                }
                Link(destination: URL(string: "https://fedenchukvitek-a11y.github.io/polevaya-pomosch/support.html")!) {
                    Label("Поддержка", systemImage: "questionmark.circle")
                }
                Link(destination: URL(string: "https://fedenchukvitek-a11y.github.io/polevaya-pomosch/privacy.html")!) {
                    Label("Конфиденциальность", systemImage: "hand.raised")
                }
            }

            Section {
                DisclaimerBanner()
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
            }

            Section {
                LabeledContent("Версия", value: appVersion)
            }
        }
        .navigationTitle("Настройки")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Готово") {
                    dismiss()
                }
            }
        }
        .confirmationDialog(
            "Сбросить прогресс?",
            isPresented: $showResetDialog,
            titleVisibility: .visible
        ) {
            Button("Сбросить", role: .destructive) {
                store.progress.reset()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Отметки об изученных уроках и закладки будут удалены.")
        }
    }

    private var textScaleBinding: Binding<Double> {
        Binding(
            get: { store.progress.textScale },
            set: { store.progress.setTextScale($0) }
        )
    }

    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }
}
