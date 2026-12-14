import SwiftUI

struct IllustrationCard: View {
    let id: String
    var caption: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

            if let caption {
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch id {
        case "zones": ZonesIllustration()
        case "kulak": KulakIllustration()
        case "tourniquet": TourniquetIllustration()
        case "recovery": RecoveryIllustration()
        case "triage": TriageIllustration()
        case "hypothermia": HypothermiaIllustration()
        case "chestseal": ChestSealIllustration()
        default:
            HStack(spacing: 8) {
                Image(systemName: "photo")
                Text("Иллюстрация недоступна")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Зоны

struct ZonesIllustration: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            layer(title: "ХОЛОДНАЯ", detail: "эвакуация, сортировка", color: Theme.calm)
            layer(title: "ТЁПЛАЯ", detail: "основная помощь", color: Theme.warning)
                .padding(26)
            layer(title: "ГОРЯЧАЯ", detail: "только остановка кровотечения", color: Theme.danger)
                .padding(52)
        }
        .frame(height: 250)
    }

    private func layer(title: String, detail: String, color: Color) -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(color.opacity(0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(color.opacity(0.4), lineWidth: 1.5)
            )
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 9, weight: .bold))
                        .tracking(0.6)
                        .foregroundStyle(color)
                    Text(detail)
                        .font(.system(size: 8))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
            }
    }
}

// MARK: - КУЛАК и БАРИН

struct KulakIllustration: View {
    private let kulak: [(letter: String, title: String, detail: String)] = [
        ("К", "Кровотечение", "жгут или тампонада"),
        ("У", "Удушье", "дыхательные пути"),
        ("Л", "Лёгкие", "раны груди"),
        ("А", "Артерии", "шок, пульс, сознание"),
        ("К", "Колотун", "гипотермия: укрыть, согреть")
    ]

    private let barin: [(letter: String, title: String, detail: String)] = [
        ("Б", "Боль", "обезболивание по протоколу"),
        ("А", "Антибиотик", "по назначению медика"),
        ("Р", "Раны", "ревизия и повязки"),
        ("И", "Иммобилизация", "шина или фиксация"),
        ("Н", "Носилки", "эвакуация и передача")
    ]

    private let colors: [Color] = [Theme.danger, Theme.warning, Theme.calm, Theme.purple, Theme.accent]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            group(title: "КУЛАК", items: kulak)
            group(title: "БАРИН", items: barin)
        }
    }

    private func group(title: String, items: [(letter: String, title: String, detail: String)]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundStyle(.secondary)

            ForEach(items.indices, id: \.self) { index in
                HStack(spacing: 10) {
                    Text(items[index].letter)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(colors[index % colors.count], in: Circle())

                    VStack(alignment: .leading, spacing: 1) {
                        Text(items[index].title)
                            .font(.subheadline.weight(.semibold))
                        Text(items[index].detail)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                }
            }
        }
    }
}

// MARK: - Жгут

struct TourniquetIllustration: View {
    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(Theme.fill)
                    .frame(width: 84, height: 200)
                    .overlay(
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                            .stroke(Color.secondary.opacity(0.22), lineWidth: 1)
                    )

                Circle()
                    .fill(Theme.danger)
                    .frame(width: 16, height: 16)
                    .offset(y: 40)
                Circle()
                    .stroke(Theme.danger.opacity(0.3), lineWidth: 2)
                    .frame(width: 32, height: 32)
                    .offset(y: 40)

                RoundedRectangle(cornerRadius: 4)
                    .fill(Theme.danger)
                    .frame(width: 100, height: 18)
                    .offset(y: -20)

                Capsule()
                    .fill(Color.primary.opacity(0.65))
                    .frame(width: 6, height: 92)
                    .rotationEffect(.degrees(24))
                    .offset(y: -20)

                Image(systemName: "arrow.up")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.secondary)
                    .offset(x: 58, y: 26)
                Text("выше")
                    .font(.system(size: 8))
                    .foregroundStyle(.secondary)
                    .offset(x: 58, y: 40)
            }
            .frame(width: 140, height: 220)

            VStack(alignment: .leading, spacing: 12) {
                legend(color: Theme.danger, title: "Жгут", detail: "5–7 см выше раны, не на сустав")
                legend(color: Color.primary.opacity(0.65), title: "Вороток", detail: "затягивать до остановки крови")
                legend(color: Theme.danger, title: "Рана", detail: "источник кровотечения")
            }

            Spacer(minLength: 0)
        }
    }

    private func legend(color: Color, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
                .padding(.top, 4)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption.weight(.semibold))
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Устойчивое боковое положение

struct RecoveryIllustration: View {
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Capsule()
                    .fill(Theme.hairline.opacity(0.5))
                    .frame(width: 250, height: 2)
                    .offset(y: 74)

                Capsule()
                    .fill(Theme.fill)
                    .frame(width: 82, height: 20)
                    .rotationEffect(.degrees(18))
                    .offset(x: -62, y: 44)

                Circle()
                    .fill(Theme.fill)
                    .overlay(Circle().stroke(Color.secondary.opacity(0.22), lineWidth: 1))
                    .frame(width: 40, height: 40)
                    .offset(x: -96, y: 8)

                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Theme.fill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color.secondary.opacity(0.22), lineWidth: 1)
                    )
                    .frame(width: 116, height: 50)
                    .offset(x: -22, y: 34)

                Capsule()
                    .fill(Theme.fill)
                    .frame(width: 104, height: 32)
                    .rotationEffect(.degrees(-28))
                    .offset(x: 72, y: 6)

                Capsule()
                    .fill(Theme.fill)
                    .frame(width: 92, height: 28)
                    .rotationEffect(.degrees(34))
                    .offset(x: 96, y: 44)
            }
            .frame(height: 150)

            HStack(spacing: 6) {
                Pill(text: "голова запрокинута", symbol: "arrow.up", color: Theme.calm)
                Pill(text: "колено согнуто", symbol: "arrow.turn.down.right", color: Theme.accent)
            }
        }
    }
}

// MARK: - Сортировка

struct TriageIllustration: View {
    private let categories: [(title: String, detail: String, color: Color)] = [
        ("Немедленно", "угроза жизни", Theme.danger),
        ("Отсроченно", "тяжёлые, стабильные", Theme.warning),
        ("Минимально", "лёгкие ранения", Theme.success),
        ("Ожидание", "крайне тяжёлые", Color.secondary)
    ]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(categories.indices, id: \.self) { index in
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(categories[index].color)
                        .frame(width: 6, height: 26)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(categories[index].title)
                            .font(.subheadline.weight(.semibold))
                        Text(categories[index].detail)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 5)
                .padding(.horizontal, 10)
                .background(categories[index].color.opacity(0.07), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }
}

// MARK: - Гипотермия

struct HypothermiaIllustration: View {
    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Capsule()
                    .fill(Theme.hairline.opacity(0.5))
                    .frame(width: 130, height: 2)
                    .offset(y: 62)

                Circle()
                    .fill(Theme.fill)
                    .overlay(Circle().stroke(Color.secondary.opacity(0.22), lineWidth: 1))
                    .frame(width: 30, height: 30)
                    .offset(x: 6, y: -40)

                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.fill)
                    .frame(width: 76, height: 76)
                    .offset(y: 12)

                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Theme.calm.opacity(0.25))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Theme.calm.opacity(0.5), lineWidth: 1)
                    )
                    .frame(width: 92, height: 56)
                    .offset(y: 24)

                Image(systemName: "thermometer.snowflake")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.calm)
                    .offset(x: 46, y: -18)
            }
            .frame(width: 140, height: 150)

            VStack(alignment: .leading, spacing: 10) {
                legend(icon: "square.fill", text: "изоляция от земли")
                legend(icon: "shield.fill", text: "защита от ветра")
                legend(icon: "bed.double.fill", text: "термоодеяло, сухая одежда")
                legend(icon: "person.fill", text: "укройте голову")
            }

            Spacer(minLength: 0)
        }
    }

    private func legend(icon: String, text: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(Theme.calm)
                .frame(width: 14)
            Text(text)
                .font(.caption2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Рана груди

struct ChestSealIllustration: View {
    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Theme.fill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color.secondary.opacity(0.22), lineWidth: 1)
                    )
                    .frame(width: 120, height: 160)

                Circle()
                    .fill(Theme.danger)
                    .frame(width: 14, height: 14)
                    .offset(x: -30, y: -20)
                Circle()
                    .stroke(Theme.danger.opacity(0.3), lineWidth: 2)
                    .frame(width: 30, height: 30)
                    .offset(x: -30, y: -20)

                RoundedRectangle(cornerRadius: 5)
                    .fill(Theme.calm.opacity(0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(Theme.calm, lineWidth: 1.5)
                    )
                    .frame(width: 58, height: 58)
                    .offset(x: -30, y: -20)

                Text("плёнка")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(.white)
                    .offset(x: -30, y: -20)
            }
            .frame(width: 140, height: 170)

            VStack(alignment: .leading, spacing: 10) {
                legend(text: "рана закрыта герметично")
                legend(text: "клапан выпускает воздух")
                legend(text: "следите за дыханием")
                legend(text: "ухудшение — срочная эвакуация")
            }

            Spacer(minLength: 0)
        }
    }

    private func legend(text: String) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 10))
                .foregroundStyle(Theme.calm)
                .padding(.top, 1)
            Text(text)
                .font(.caption2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
