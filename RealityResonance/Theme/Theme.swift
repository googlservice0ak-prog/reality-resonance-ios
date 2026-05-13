import SwiftUI

enum Theme {
    static let deepNight = Color(red: 0.02, green: 0.02, blue: 0.06)
    static let nightIndigo = Color(red: 0.06, green: 0.06, blue: 0.14)
    static let gold = Color(red: 0.91, green: 0.78, blue: 0.49)
    static let aqua = Color(red: 0.50, green: 0.85, blue: 0.91)
    static let magenta = Color(red: 0.85, green: 0.55, blue: 0.80)
    static let starlight = Color.white.opacity(0.88)
    static let dim = Color.white.opacity(0.55)

    static let titleFont = Font.system(size: 28, weight: .light, design: .serif)
    static let sectionFont = Font.system(size: 13, weight: .medium, design: .rounded)
        .smallCaps()
    static let bodyFont = Font.system(size: 16, weight: .regular, design: .rounded)
    static let monoFont = Font.system(size: 14, weight: .medium, design: .monospaced)
}
