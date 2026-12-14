import SwiftUI

struct ToolsView: View {
    var body: some View {
        List {
            Section("На месте") {
                NavigationLink {
                    TourniquetTimerView()
                } label: {
                    ToolRow(
                        title: "Таймер жгута",
                        subtitle: "Время наложения и напоминание",
                        symbol: "timer",
                        color: Theme.danger
                    )
                }

                NavigationLink {
                    MISTView()
                } label: {
                    ToolRow(
                        title: "Карточка MIST",
                        subtitle: "Короткая передача пострадавшего",
                        symbol: "doc.text.fill",
                        color: Theme.calm
                    )
                }

                NavigationLink {
                    IFAKView()
                } label: {
                    ToolRow(
                        title: "Аптечка",
                        subtitle: "Проверка комплектации",
                        symbol: "cross.case.fill",
                        color: Theme.success
                    )
                }
            }

            Section("Справочник") {
                NavigationLink {
                    ReferenceView()
                } label: {
                    ToolRow(
                        title: "Шпаргалки",
                        subtitle: "Ключевые действия по темам",
                        symbol: "book.closed.fill",
                        color: Theme.accent
                    )
                }

                NavigationLink {
                    AboutView()
                } label: {
                    ToolRow(
                        title: "О приложении",
                        subtitle: "Источники и дисклеймер",
                        symbol: "info.circle.fill",
                        color: .secondary
                    )
                }
            }

            Section {
                DisclaimerBanner()
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Инструменты")
    }
}

struct ToolRow: View {
    let title: String
    let subtitle: String
    let symbol: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
    }
}
