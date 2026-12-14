import SwiftUI

struct QuizView: View {
    @Environment(AppStore.self) private var store

    @State private var index = 0
    @State private var selected: Int?
    @State private var score = 0
    @State private var finished = false

    private var questions: [QuizQuestion] {
        store.content.quiz
    }

    var body: some View {
        Group {
            if questions.isEmpty {
                ContentUnavailableView(
                    "Нет вопросов",
                    systemImage: "questionmark.circle",
                    description: Text("Проверьте файл content.json в ресурсах приложения.")
                )
            } else if finished {
                resultView
            } else {
                questionView
            }
        }
        .background(Theme.grouped.ignoresSafeArea())
        .navigationTitle("Проверка знаний")
    }

    // MARK: - Вопрос

    private var current: QuizQuestion {
        questions[min(index, questions.count - 1)]
    }

    private var isAnswered: Bool {
        selected != nil
    }

    private var questionView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Вопрос \(index + 1) из \(questions.count)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(score) верно")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.success)
                    }
                    ProgressView(value: Double(index), total: Double(questions.count))
                        .tint(Theme.accent)
                }

                Text(current.question)
                    .font(.title3.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 8) {
                    ForEach(current.options.indices, id: \.self) { optionIndex in
                        optionRow(optionIndex)
                    }
                }

                if isAnswered {
                    Callout(
                        kind: selected == current.correct ? .success : .warning,
                        text: current.explanation
                    )
                    nextButton
                }
            }
            .padding(16)
            .padding(.bottom, 12)
        }
    }

    private func optionRow(_ optionIndex: Int) -> some View {
        let answered = isAnswered
        let isCorrect = optionIndex == current.correct
        let isSelected = selected == optionIndex

        let showCorrect = answered && isCorrect
        let showWrong = answered && isSelected && !isCorrect

        let borderColor: Color = showCorrect ? Theme.success : (showWrong ? Theme.danger : Theme.hairline.opacity(0.6))
        let fillColor: Color = showCorrect ? Theme.success.opacity(0.10) : (showWrong ? Theme.danger.opacity(0.10) : Theme.card)

        return Button {
            guard !answered else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                selected = optionIndex
                if optionIndex == current.correct {
                    score += 1
                }
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: symbol(showCorrect: showCorrect, showWrong: showWrong))
                    .font(.subheadline)
                    .foregroundStyle(showCorrect ? Theme.success : (showWrong ? Theme.danger : Color.secondary))
                    .padding(.top, 1)
                Text(current.options[optionIndex])
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(fillColor, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(answered)
    }

    private func symbol(showCorrect: Bool, showWrong: Bool) -> String {
        if showCorrect { return "checkmark.circle.fill" }
        if showWrong { return "xmark.circle.fill" }
        return "circle"
    }

    private var nextButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                if index + 1 < questions.count {
                    index += 1
                    selected = nil
                } else {
                    finished = true
                    let percent = Int((Double(score) / Double(questions.count) * 100).rounded())
                    store.progress.recordQuiz(percent: percent)
                }
            }
        } label: {
            Text(index + 1 < questions.count ? "Следующий вопрос" : "Показать результат")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }

    // MARK: - Результат

    private var percent: Int {
        guard !questions.isEmpty else { return 0 }
        return Int((Double(score) / Double(questions.count) * 100).rounded())
    }

    private var verdict: (title: String, text: String, color: Color) {
        switch percent {
        case 90...:
            return ("Отличный результат", "Материал усвоен. Повторите алгоритм через несколько дней, чтобы навык закрепился.", Theme.success)
        case 70...:
            return ("Хороший результат", "Основа есть. Пробегитесь по темам, где были ошибки, и пройдите проверку ещё раз.", Theme.accent)
        case 50...:
            return ("Есть над чем поработать", "Перечитайте модули про кровотечения и дыхание — это ключевые темы.", Theme.warning)
        default:
            return ("Нужно повторить", "Начните с модуля «Основы» и алгоритма «КУЛАК», затем вернитесь к проверке.", Theme.danger)
        }
    }

    private var resultView: some View {
        ScrollView {
            VStack(spacing: 18) {
                Card {
                    VStack(spacing: 14) {
                        ProgressRing(progress: Double(percent) / 100, size: 110, lineWidth: 10, tint: verdict.color)
                        Text(verdict.title)
                            .font(.title3.weight(.bold))
                            .multilineTextAlignment(.center)
                        Text("Верных ответов: \(score) из \(questions.count)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(verdict.text)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)
                }

                if let best = store.progress.quizBestPercent {
                    HStack(spacing: 8) {
                        Image(systemName: "trophy.fill")
                            .foregroundStyle(Theme.warning)
                        Text("Лучший результат: \(best)%")
                            .font(.subheadline.weight(.semibold))
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .background(Theme.warning.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        index = 0
                        selected = nil
                        score = 0
                        finished = false
                    }
                } label: {
                    Label("Пройти ещё раз", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                DisclaimerBanner()
            }
            .padding(16)
            .padding(.bottom, 12)
        }
    }
}
