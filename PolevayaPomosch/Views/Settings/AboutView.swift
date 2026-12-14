import SwiftUI

struct AboutView: View {
    private let sources: [(title: String, url: String)] = [
        ("Stop the Bleed", "https://www.stopthebleed.org"),
        ("TCCC / Deployed Medicine", "https://deployedmedicine.com"),
        ("Международный Комитет Красного Креста", "https://www.icrc.org/ru")
    ]

    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Полевая помощь")
                            .font(.title3.weight(.bold))
                        Text("Учебное приложение по основам первой помощи в полевых условиях. Версия \(appVersion).")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Статус проекта")
                            .font(.headline)
                        Text("Это самостоятельный учебный проект, не связанный с какой-либо организацией или ведомством. Тексты и иллюстрации подготовлены специально для этого приложения и обобщают открытые рекомендации по первой помощи.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Важно")
                            .font(.headline)
                        Text("Материалы не заменяют очный курс и не являются медицинской рекомендацией. Приёмы выполняйте только в пределах своей подготовки и по действующим протоколам. Перед публикацией в App Store контент должен проверить квалифицированный инструктор.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(text: "Источники для сверки")
                    Card {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(sources.indices, id: \.self) { index in
                                if let url = URL(string: sources[index].url) {
                                    Link(destination: url) {
                                        HStack(spacing: 10) {
                                            Text(sources[index].title)
                                                .font(.subheadline)
                                                .foregroundStyle(.primary)
                                            Spacer(minLength: 0)
                                            Image(systemName: "arrow.up.right")
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(.tertiary)
                                        }
                                        .padding(.vertical, 10)
                                    }
                                    if index < sources.count - 1 {
                                        Divider()
                                    }
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(text: "Помощь")
                    Card {
                        VStack(alignment: .leading, spacing: 0) {
                            Link(destination: URL(string: "https://fedenchukvitek-a11y.github.io/polevaya-pomosch/support.html")!) {
                                HStack(spacing: 10) {
                                    Label("Поддержка и частые вопросы", systemImage: "questionmark.circle")
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)
                                    Spacer(minLength: 0)
                                    Image(systemName: "arrow.up.right")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 10)
                            }
                            Divider()
                            Link(destination: URL(string: "https://fedenchukvitek-a11y.github.io/polevaya-pomosch/privacy.html")!) {
                                HStack(spacing: 10) {
                                    Label("Политика конфиденциальности", systemImage: "hand.raised")
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)
                                    Spacer(minLength: 0)
                                    Image(systemName: "arrow.up.right")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 10)
                            }
                        }
                    }
                }

                Text("© 2026. Учебный проект. Иллюстрации нарисованы средствами SwiftUI.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)

                DisclaimerBanner()
            }
            .padding(16)
            .padding(.bottom, 12)
        }
        .background(Theme.grouped.ignoresSafeArea())
        .navigationTitle("О приложении")
        .navigationBarTitleDisplayMode(.inline)
    }
}
