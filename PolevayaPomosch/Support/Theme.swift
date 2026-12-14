import SwiftUI
import UIKit

enum Theme {
    static let accent = Color(hex: 0x1F8A70)
    static let danger = Color(hex: 0xC0392B)
    static let warning = Color(hex: 0xD68910)
    static let success = Color(hex: 0x2E7D5B)
    static let calm = Color(hex: 0x3B6EA5)
    static let purple = Color(hex: 0x6C5CE7)

    static let muted = Color(uiColor: .secondaryLabel)
    static let grouped = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let fill = Color(uiColor: .tertiarySystemFill)
    static let hairline = Color(uiColor: .separator)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

extension Module {
    var tint: Color {
        switch accent {
        case "red": return Theme.danger
        case "orange": return Theme.warning
        case "blue": return Theme.calm
        case "green": return Theme.success
        case "purple": return Theme.purple
        default: return Theme.accent
        }
    }
}
