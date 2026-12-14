import SwiftUI

struct TourniquetTimerView: View {
    @Environment(AppStore.self) private var store
    @State private var site = "Бедро"

    private let sites = ["Бедро", "Плечо", "Предплечье", "Голень", "Другое"]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let start = store.tourniquet.startedAt {
                    activeCard(start: start)
                } else {
                    startCard
                }

                rulesCard
                DisclaimerBanner()
            }
            .padding(16)
            .padding(.bottom, 12)
        }
        .background(Theme.grouped.ignoresSafeArea())
        .navigationTitle("Таймер жгута")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Активный таймер

    private func activeCard(start: Date) -> some View {
        Card {
            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Theme.danger)
                        .frame(width: 8, height: 8)
                    Text("Жгут наложен")
                        .font(.headline)
                    Spacer(minLength: 0)
                }

                Text(store.tourniquet.site.isEmpty ? "Место не указано" : store.tourniquet.site)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(timerInterval: start...Date.distantFuture, countsDown: false)
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Theme.danger)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                Text("Начало: \(start.formatted(date: .omitted, time: .standard))")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button(role: .destructive) {
                    store.tourniquet.stop()
                } label: {
                    Label("Сбросить таймер", systemImage: "stop.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Запуск

    private var startCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text("Где наложен жгут?")
                    .font(.subheadline.weight(.semibold))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(sites, id: \.self) { item in
                            Button {
                                site = item
                            } label: {
                                Text(item)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(site == item ? Color.white : Color.primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(site == item ? Theme.accent : Theme.fill, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Button {
                    store.tourniquet.start(site: site)
                } label: {
                    Label("Запустить таймер", systemImage: "timer")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
    }

    // MARK: - Правила

    private var rulesCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text("Памятка")
                    .font(.subheadline.weight(.semibold))

                BulletRow(text: "Запишите время наложения на жгуте, коже или в карточке.")
                BulletRow(text: "Сообщите это время при передаче пострадавшего.")
                BulletRow(text: "Не ослабляйте и не снимайте жгут без медицинских показаний.")
                BulletRow(text: "Таймер — подсказка для памяти, а не замена записи.")
            }
        }
    }
}
