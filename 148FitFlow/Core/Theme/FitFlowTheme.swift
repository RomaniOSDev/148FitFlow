import SwiftUI

enum FitFlowColors {
    static let primaryBlue = Color(hex: "#1565A8")
    static let accentGreen = Color(hex: "#4CBB17")
    static let appBackground = Color(hex: "#E8EAF0")
    static let cardWhite = Color(hex: "#FFFFFF")
    static let cardSurface = Color(hex: "#F0F2F5")
    static let cardHeader = Color(hex: "#F5F7FA")
    static let primaryText = Color(hex: "#1C1C1E")
    static let secondaryText = Color(hex: "#6B7280")
    static let hintText = Color(hex: "#8E8E93")
    static let cardBorder = Color(hex: "#E0E4EA")
    static let blueBanner = Color(hex: "#DBEAFE")
    static let pinkBanner = Color(hex: "#FCE7F3")
    static let greenBanner = Color(hex: "#D1FAE5")
    static let yellowBanner = Color(hex: "#FEF3C7")
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let red: Double
        let green: Double
        let blue: Double
        switch cleaned.count {
        case 6:
            red = Double((value >> 16) & 0xFF) / 255.0
            green = Double((value >> 8) & 0xFF) / 255.0
            blue = Double(value & 0xFF) / 255.0
        default:
            red = 0
            green = 0
            blue = 0
        }

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }
}
