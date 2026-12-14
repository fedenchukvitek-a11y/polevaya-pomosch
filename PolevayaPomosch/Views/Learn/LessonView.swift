import SwiftUI

struct LessonView: View {
    @Environment(AppStore.self) private var store
    let lesson: Lesson

    private var done: Bool {
        store.progress.isCompleted(lesson.id)
    }

    private var module: Module? {
        store.content.module(forLesson: lesson.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                ForEach(Array(lesson.blocks.enumerated()), id: \.offset) { _, block in
                    BlockView(block: block)
                }

                completionCard
                DisclaimerBanner()
            }
            .padding(16)
            .padding(.bottom, 20)
        }
        .background(Theme.grouped.ignoresSafeArea())
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.progress.toggleBookmark(lesson.id)
                } label: {
                    Image(systemName: store.progress.isBookmarked(lesson.id) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityLabel("Добавить в закладки")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Pill(text: "\(lesson.minutes) мин", symbol: "clock")
                if let module {
                    Pill(text: module.title, symbol: module.symbol, color: module.tint)
                }
            }
            Text(lesson.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var completionCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(done ? "Урок изучен" : "Отметьте, когда разберётесь с темой")
                    .font(.subheadline.weight(.semibold))
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        store.progress.setCompleted(lesson.id, !done)
                    }
                } label: {
                    Label(
                        done ? "Снять отметку" : "Отметить как изученное",
                        systemImage: done ? "arrow.uturn.backward" : "checkmark.circle"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(done ? Theme.accent : Theme.success)
            }
        }
    }
}
