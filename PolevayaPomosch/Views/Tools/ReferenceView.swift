import SwiftUI

struct ReferenceCard: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let color: Color
    let points: [String]
}

struct ReferenceView: View {
    private let cards: [ReferenceCard] = [
        ReferenceCard(
            id: "kulak",
            title: "КУЛАК",
            symbol: "list.bullet.rectangle.fill",
            color: Theme.danger,
            points: [
                "К — кровотечение: жгут или тампонада",
                "У — удушье: проходимость дыхательных путей",
                "Л — лёгкие: раны груди, пневмоторакс",
                "А — артерии: шок, пульс, сознание",
                "К — колотун: гипотермия, укрыть и согреть"
            ]
        ),
        ReferenceCard(
            id: "barin",
            title: "БАРИН",
            symbol: "checklist",
            color: Theme.accent,
            points: [
                "Б — боль: обезболивание по протоколу",
                "А — антибиотик: по назначению медика",
                "Р — раны: ревизия всего тела и повязки",
                "И — иммобилизация: шина или фиксация",
                "Н — носилки: эвакуация и передача по MIST"
            ]
        ),
        ReferenceCard(
            id: "tourniquet",
            title: "Жгут",
            symbol: "bandage.fill",
            color: Theme.danger,
            points: [
                "5–7 см выше раны, не на сустав",
                "Затягивать до полной остановки крови",
                "Не помогает — второй жгут рядом или выше",
                "Время наложения — записать и передать",
                "Не ослаблять без медицинских показаний"
            ]
        ),
        ReferenceCard(
            id: "packing",
            title: "Тампонада раны",
            symbol: "hand.raised.fill",
            color: Theme.danger,
            points: [
                "Плотно заполнить рану до дна",
                "Давить обеими руками не менее 3 минут",
                "Наложить давящую повязку",
                "Пропиталась — добавить слой, не снимая старый"
            ]
        ),
        ReferenceCard(
            id: "chest",
            title: "Грудная клетка",
            symbol: "lungs.fill",
            color: Theme.calm,
            points: [
                "Осмотреть грудь спереди и сзади",
                "Закрыть рану герметично",
                "Следить за дыханием и сознанием",
                "Ухудшение — срочная эвакуация"
            ]
        ),
        ReferenceCard(
            id: "hypothermia",
            title: "Гипотермия",
            symbol: "thermometer.snowflake",
            color: Theme.calm,
            points: [
                "Изолировать от земли",
                "Снять мокрую одежду",
                "Укрыть, включая голову",
                "Согревать грудь, подмышки, пах"
            ]
        ),
        ReferenceCard(
            id: "evac",
            title: "Передача MIST",
            symbol: "doc.text.fill",
            color: Theme.purple,
            points: [
                "M — механизм и время",
                "I — повреждения",
                "S — признаки",
                "T — помощь и время"
            ]
        ),
        ReferenceCard(
            id: "call",
            title: "Вызов помощи",
            symbol: "phone.fill",
            color: Theme.warning,
            points: [
                "Единый номер: 112",
                "Адрес и ориентиры",
                "Что случилось и сколько пострадавших",
                "Угрозы на месте и подходы"
            ]
        )
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(cards) { card in
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                Image(systemName: card.symbol)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(card.color)
                                    .frame(width: 32, height: 32)
                                    .background(card.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                                Text(card.title)
                                    .font(.headline)
                                Spacer(minLength: 0)
                            }

                            VStack(alignment: .leading, spacing: 7) {
                                ForEach(Array(card.points.enumerated()), id: \.offset) { _, point in
                                    HStack(alignment: .top, spacing: 8) {
                                        Circle()
                                            .fill(card.color.opacity(0.7))
                                            .frame(width: 4, height: 4)
                                            .padding(.top, 7)
                                        Text(point)
                                            .font(.subheadline)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                        }
                    }
                }

                DisclaimerBanner()
            }
            .padding(16)
            .padding(.bottom, 12)
        }
        .background(Theme.grouped.ignoresSafeArea())
        .navigationTitle("Шпаргалки")
        .navigationBarTitleDisplayMode(.inline)
    }
}
