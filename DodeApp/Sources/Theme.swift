import SwiftUI

// Paleta duotônica reversível do DôDe.
// Escuro (padrão): fundo #5A544E, traço #D6CABA. Claro: invertido.
enum DodePalette {
    static let warmDark = Color(hex: 0x5A544E)
    static let warmLight = Color(hex: 0xD6CABA)

    static func paper(dark: Bool) -> Color { dark ? warmDark : warmLight }
    static func ink(dark: Bool) -> Color { dark ? warmLight : warmDark }
}

extension Color {
    init(hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

extension Font {
    /// Display desenhada à mão (títulos, fala do dôde).
    static func shantell(_ size: CGFloat, bold: Bool = false) -> Font {
        .custom(bold ? "ShantellSans-SemiBold" : "ShantellSans-Regular", size: size)
    }
    /// Números (timer, moedas, preços).
    static func fredoka(_ size: CGFloat, bold: Bool = false) -> Font {
        .custom(bold ? "Fredoka-SemiBold" : "Fredoka-Medium", size: size)
    }
    /// UI / corpo — arredondada nativa (SF Rounded).
    static func cozy(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}
