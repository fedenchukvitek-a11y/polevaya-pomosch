import SwiftUI

struct ModuleDetailView: View {
    @Environment(AppStore.self) private var store
    let module: Module

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                SectionTitle(text: "Уроки")
                ForEach(Array(module.lessons.enumerated()), id: \.element.id) { index, lesson in
                    NavigationLink {
                        LessonView(lesson: lesson)
                    } label: {
                        LessonRow(index: index + 1, lesson: lesson)
                    }
                    .buttonStyle(.plain)
                }
                DisclaimerBanner()
            }
            .padding(16)
            .padding(.bottom, 12)
        }
        .background(Theme.grouped.ignoresSafeArea())
        .navigationTitle(module.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    Image(systemName: module.symbol)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(module.tint)
                        .frame(width: 54, height: 54)
                        .background(module.tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(module.title)
                            .font(.title3.weight(.bold))
                        Text(module.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }

                HStack(spacing: 10) {
                    ProgressView(value: store.progress.fraction(in: module))
                        .tint(module.tint)
                    Text("\(store.progress.completedCount(in: module)) из \(module.lessons.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .layoutPriority(1)
                }
            }
        }
    }
}

struct LessonRow: View {
    @Environment(AppStore.self) private var store
    let index: Int
    let lesson: Lesson

    private var done: Bool {
        store.progress.isCompleted(lesson.id)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(done ? Theme.success : Theme.accent.opacity(0.12))
                if done {
                    Image(systemName: "checkmark")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                } else {
                    Text("\(index)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.accent)
                }
            }
            .frame(width: 26, height: 26)

            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(lesson.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                HStack(spacing: 8) {
                    Pill(text: "\(lesson.minutes) мин", symbol: "clock", color: Theme.muted)
                    if store.progress.isBookmarked(lesson.id) {
                        Image(systemName: "bookmark.fill")
                            .font(.caption2)
                            .foregroundStyle(Theme.accent)
                    }
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding(14)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
