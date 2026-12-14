import SwiftUI

struct AlgorithmView: View {
    @Environment(AppStore.self) private var store

    @State private var stepIndex = 0
    @State private var selectedOptionID: Int?
    @State private var finished = false

    private let steps = AlgorithmContent.steps

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if finished {
                    summary
                } else {
                    progress
                    stepCard
                    if let option = selectedOption {
                        feedback(for: option)
                        nextButton
                    }
                }
                DisclaimerBanner()
            }
            .padding(16)
            .padding(.bottom, 12)
        }
        .background(Theme.grouped.ignoresSafeArea())
        .navigationTitle("Алгоритм КУЛАК и БАРИН")
    }

    // MARK: - Данные

    private var step: AlgorithmStep {
        steps[min(stepIndex, steps.count - 1)]
    }

    private var selectedOption: AlgorithmOption? {
        guard let selectedOptionID else { return nil }
        return step.options.first { $0.id == selectedOptionID }
    }

    private var isAnswered: Bool {
        selectedOptionID != nil
    }

    // MARK: - Шаги

    private var progress: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(stages.indices, id: \.self) { stageIndex in
                VStack(alignment: .leading, spacing: 5) {
                    Text(stages[stageIndex].name)
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 6) {
                        ForEach(Array(stages[stageIndex].range), id: \.self) { index in
                            letterChip(letter: steps[index].letter, index: index)
                            if index < stages[stageIndex].range.upperBound - 1 {
                                Capsule()
                                    .fill(index < stepIndex ? Theme.accent.opacity(0.5) : Theme.hairline.opacity(0.5))
                                    .frame(height: 2)
                            }
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var stages: [(name: String, range: Range<Int>)] {
        let split = min(5, steps.count)
        return [("КУЛАК", 0..<split), ("БАРИН", split..<steps.count)]
    }

    private func stageName(for index: Int) -> String {
        index < 5 ? "КУЛАК" : "БАРИН"
    }

    private func letterChip(letter: String, index: Int) -> some View {
        let isCurrent = index == stepIndex
        let isPassed = index < stepIndex
        let color = isCurrent || isPassed ? Theme.accent : Color.secondary
        return Text(letter)
            .font(.system(size: 14, weight: .heavy, design: .rounded))
            .foregroundStyle(isCurrent ? Color.white : color)
            .frame(width: 32, height: 32)
            .background(
                Circle().fill(isCurrent ? Theme.accent : (isPassed ? Theme.accent.opacity(0.16) : Theme.card))
            )
            .overlay(
                Circle().stroke(isPassed || isCurrent ? Color.clear : Theme.hairline.opacity(0.6), lineWidth: 1)
            )
    }

    private var stepCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    Text(step.letter)
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(Theme.accent, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title)
                            .font(.headline)
                        Text("\(stageName(for: stepIndex)) · шаг \(stepIndex + 1) из \(steps.count)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }

                Text(step.prompt)
                    .font(.subheadline)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 8) {
                    ForEach(step.options) { option in
                        optionRow(option)
                    }
                }
            }
        }
    }

    private func optionRow(_ option: AlgorithmOption) -> some View {
        let answered = isAnswered
        let isSelected = selectedOptionID == option.id
        let showCorrect = answered && option.isCorrect
        let showWrong = answered && isSelected && !option.isCorrect

        let borderColor: Color = showCorrect ? Theme.success : (showWrong ? Theme.danger : Theme.hairline.opacity(0.6))
        let fillColor: Color = showCorrect ? Theme.success.opacity(0.10) : (showWrong ? Theme.danger.opacity(0.10) : Theme.grouped)

        return Button {
            guard !answered else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedOptionID = option.id
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: iconName(showCorrect: showCorrect, showWrong: showWrong))
                    .font(.subheadline)
                    .foregroundStyle(showCorrect ? Theme.success : (showWrong ? Theme.danger : Color.secondary))
                    .padding(.top, 1)
                Text(option.text)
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

    private func iconName(showCorrect: Bool, showWrong: Bool) -> String {
        if showCorrect { return "checkmark.circle.fill" }
        if showWrong { return "xmark.circle.fill" }
        return "circle"
    }

    private func feedback(for option: AlgorithmOption) -> some View {
        Callout(kind: option.isCorrect ? .success : .warning, text: option.feedback)
    }

    private var nextButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                if stepIndex + 1 < steps.count {
                    stepIndex += 1
                    selectedOptionID = nil
                } else {
                    finished = true
                }
            }
        } label: {
            Text(stepIndex + 1 < steps.count ? "Следующий шаг" : "Завершить")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }

    // MARK: - Итог

    private var summary: some View {
        VStack(alignment: .leading, spacing: 16) {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.success)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Алгоритм пройден")
                                .font(.headline)
                            Text("КУЛАК → БАРИН · \(steps.count) шагов")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }

                    Text("Сначала «КУЛАК» — то, что убивает в первые минуты. Затем «БАРИН» — боль, раны, иммобилизация и эвакуация. Если состояние ухудшилось, возвращайтесь к «КУЛАК».")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            stepIndex = 0
                            selectedOptionID = nil
                            finished = false
                        }
                    } label: {
                        Label("Пройти заново", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }

            HStack(spacing: 12) {
                Image(systemName: "timer")
                    .font(.title3)
                    .foregroundStyle(Theme.danger)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Наложили жгут?")
                        .font(.subheadline.weight(.semibold))
                    Text("Запустите таймер во вкладке «Инструменты» и запишите время наложения.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(Theme.danger.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            if let best = store.progress.quizBestPercent {
                Text("Лучший результат проверки знаний: \(best)%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
