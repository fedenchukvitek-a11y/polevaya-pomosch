import SwiftUI

struct LearnHomeView: View {
    @Environment(AppStore.self) private var store
    @State private var query = ""
    @State private var showSettings = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero
                SearchBar(text: $query)

                if let error = store.content.loadError {
                    Callout(kind: .warning, text: error)
                }

                if query.isEmpty {
                    overview
                }

                modulesSection

                if query.isEmpty && !bookmarkedLessons.isEmpty {
                    bookmarksSection
                }

                DisclaimerBanner()
            }
            .padding(16)
            .padding(.bottom, 12)
        }
        .background(Theme.grouped.ignoresSafeArea())
        .navigationTitle("Полевая помощь")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape.fill")
                }
                .accessibilityLabel("Настройки")
            }
        }
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                SettingsView()
            }
        }
    }

    // MARK: - Шапка

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "cross.case.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Полевая помощь")
                        .font(.title2.weight(.bold))
                    Text("Первый ответ до эвакуации")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            Text("Короткие уроки, интерактивный алгоритм и проверка знаний. Всё работает офлайн.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    // MARK: - Общий прогресс

    private var overview: some View {
        Card {
            HStack(spacing: 16) {
                ProgressRing(progress: overallProgress, size: 66, lineWidth: 7)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Изучено \(store.progress.completedLessons.count) из \(store.content.totalLessons) уроков")
                        .font(.subheadline.weight(.semibold))
                    Text("\(store.content.modules.count) модулей · \(store.content.totalMinutes) мин материала")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let best = store.progress.quizBestPercent {
                        Text("Лучший результат проверки: \(best)%")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var overallProgress: Double {
        guard store.content.totalLessons > 0 else { return 0 }
        return Double(store.progress.completedLessons.count) / Double(store.content.totalLessons)
    }

    // MARK: - Модули

    private var modulesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: query.isEmpty ? "Модули" : "Результаты поиска")
            if filteredModules.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Ничего не найдено")
                            .font(.subheadline.weight(.semibold))
                        Text("Попробуйте другое слово: «жгут», «дыхание», «шок».")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                ForEach(filteredModules) { module in
                    NavigationLink {
                        ModuleDetailView(module: module)
                    } label: {
                        ModuleCard(module: module)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var filteredModules: [Module] {
        let value = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !value.isEmpty else { return store.content.modules }
        return store.content.modules.filter { module in
            module.title.lowercased().contains(value)
                || module.subtitle.lowercased().contains(value)
                || module.lessons.contains { lesson in
                    lesson.title.lowercased().contains(value)
                        || lesson.summary.lowercased().contains(value)
                }
        }
    }

    // MARK: - Закладки

    private var bookmarkedLessons: [Lesson] {
        store.content.allLessons.filter { store.progress.isBookmarked($0.id) }
    }

    private var bookmarksSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "Закладки")
            ForEach(bookmarkedLessons) { lesson in
                NavigationLink {
                    LessonView(lesson: lesson)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "bookmark.fill")
                            .font(.footnote)
                            .foregroundStyle(Theme.accent)
                            .frame(width: 34, height: 34)
                            .background(Theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lesson.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Text("\(lesson.minutes) мин")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(12)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Карточка модуля

struct ModuleCard: View {
    @Environment(AppStore.self) private var store
    let module: Module

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: module.symbol)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(module.tint)
                .frame(width: 46, height: 46)
                .background(module.tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 13, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(module.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(module.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    Pill(
                        text: "\(store.progress.completedCount(in: module))/\(module.lessons.count)",
                        symbol: "checkmark",
                        color: store.progress.completedCount(in: module) == module.lessons.count ? Theme.success : module.tint
                    )
                    Pill(text: "\(module.totalMinutes) мин", symbol: "clock", color: Theme.muted)
                }
                .padding(.top, 2)

                ProgressView(value: store.progress.fraction(in: module))
                    .tint(module.tint)
                    .padding(.top, 2)
            }

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
