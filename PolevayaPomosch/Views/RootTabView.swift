import SwiftUI

struct RootTabView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        TabView {
            NavigationStack {
                LearnHomeView()
            }
            .tabItem {
                Label("Обучение", systemImage: "book.fill")
            }

            NavigationStack {
                AlgorithmView()
            }
            .tabItem {
                Label("Алгоритм", systemImage: "cross.case.fill")
            }

            NavigationStack {
                QuizView()
            }
            .tabItem {
                Label("Проверка", systemImage: "checkmark.seal.fill")
            }

            NavigationStack {
                ToolsView()
            }
            .tabItem {
                Label("Инструменты", systemImage: "wrench.and.screwdriver.fill")
            }
        }
        .dynamicTypeSize(dynamicSize)
    }

    private var dynamicSize: DynamicTypeSize {
        switch store.progress.textScale {
        case ..<0.95: return .medium
        case ..<1.1: return .large
        case ..<1.25: return .xLarge
        default: return .xxLarge
        }
    }
}
