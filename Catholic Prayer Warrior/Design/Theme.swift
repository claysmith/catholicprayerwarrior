import SwiftUI

// MARK: - Theme preference

enum ThemePreference: String, CaseIterable, Identifiable {
    case dark
    case light
    case system

    var id: String { rawValue }

    var label: String {
        switch self {
        case .dark: "Dark"
        case .light: "Light"
        case .system: "System"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .dark: .dark
        case .light: .light
        case .system: nil
        }
    }
}

// MARK: - Palette

struct ThemePalette {
    let text: Color
    let background: Color
    let backgroundElement: Color
    let backgroundSelected: Color
    let textSecondary: Color
    let accent: Color
    let accentGold: Color
    let prayerCard: Color
    let prayerCardBorder: Color

    static let light = ThemePalette(
        text: Color(hex: 0x000000),
        background: Color(hex: 0xFFFFFF),
        backgroundElement: Color(hex: 0xF0F0F3),
        backgroundSelected: Color(hex: 0xE0E1E6),
        textSecondary: Color(hex: 0x60646C),
        accent: Color(hex: 0x8B1A1A),
        // Darker than the brand gold so gold text and gold-filled controls meet
        // contrast requirements on white and on backgroundElement.
        accentGold: Color(hex: 0x86671A),
        prayerCard: Color(hex: 0xFAF8F5),
        prayerCardBorder: Color(hex: 0xE8E0D4)
    )

    static let dark = ThemePalette(
        text: Color(hex: 0xFFFFFF),
        background: Color(hex: 0x0A0A0A),
        backgroundElement: Color(hex: 0x1C1C1E),
        backgroundSelected: Color(hex: 0x2C2C2E),
        textSecondary: Color(hex: 0xB0B4BA),
        accent: Color(hex: 0xE2555B),
        accentGold: Color(hex: 0xD4AF37),
        prayerCard: Color(hex: 0x1C1C1E),
        prayerCardBorder: Color(hex: 0x3A3A3C)
    )

    static func resolved(for scheme: ColorScheme) -> ThemePalette {
        scheme == .dark ? .dark : .light
    }
}

private struct ThemePaletteKey: EnvironmentKey {
    static let defaultValue = ThemePalette.light
}

extension EnvironmentValues {
    var palette: ThemePalette {
        get { self[ThemePaletteKey.self] }
        set { self[ThemePaletteKey.self] = newValue }
    }
}

// MARK: - Brand constants

enum Brand {
    /// Splash background and light-mode accent.
    static let maroon = Color(hex: 0x8B1A1A)
    /// Gold used on the maroon splash; light enough to meet text contrast there.
    static let gold = Color(hex: 0xD9B94A)
    static let link = Color(hex: 0x3C87F7)
}

// MARK: - Color helpers

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

// MARK: - Spacing

enum Spacing {
    static let half: CGFloat = 2
    static let one: CGFloat = 4
    static let two: CGFloat = 8
    static let three: CGFloat = 16
    static let four: CGFloat = 24
    static let five: CGFloat = 32
    static let six: CGFloat = 64
}

enum Layout {
    static let maxContentWidth: CGFloat = 800
}

// MARK: - Typography

struct AppText: View {
    enum Style {
        case title
        case subtitle
        case body
        case small
        case smallBold
        case overline
    }

    private let content: String
    private let style: Style
    private let color: Color?
    private let isUppercased: Bool

    @Environment(\.palette) private var palette

    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 48
    @ScaledMetric(relativeTo: .title) private var subtitleSize: CGFloat = 32
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 16
    @ScaledMetric(relativeTo: .footnote) private var smallSize: CGFloat = 14
    @ScaledMetric(relativeTo: .caption2) private var overlineSize: CGFloat = 11

    init(
        _ content: String,
        style: Style = .body,
        color: Color? = nil,
        uppercase: Bool = false
    ) {
        self.content = content
        self.style = style
        self.color = color
        self.isUppercased = uppercase
    }

    var body: some View {
        Text(isUppercased ? content.uppercased() : content)
            .font(font)
            .tracking(tracking)
            .foregroundStyle(color ?? palette.text)
    }

    private var font: Font {
        switch style {
        case .title: .system(size: titleSize, weight: .semibold)
        case .subtitle: .system(size: subtitleSize, weight: .semibold)
        case .body: .system(size: bodySize, weight: .medium)
        case .small: .system(size: smallSize, weight: .medium)
        case .smallBold: .system(size: smallSize, weight: .bold)
        case .overline: .system(size: overlineSize, weight: .semibold)
        }
    }

    private var tracking: CGFloat {
        style == .overline ? 0.5 : 0
    }
}

/// Applies a fixed design size that still scales with Dynamic Type.
private struct ScaledFontModifier: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight, relativeTo textStyle: Font.TextStyle) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: textStyle)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight))
    }
}

extension View {
    func appFont(
        size: CGFloat,
        weight: Font.Weight = .regular,
        relativeTo textStyle: Font.TextStyle = .body
    ) -> some View {
        modifier(ScaledFontModifier(size: size, weight: weight, relativeTo: textStyle))
    }
}

// MARK: - Shared controls

struct ToggleSwitch: View {
    let isOn: Bool

    @Environment(\.palette) private var theme

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(isOn ? theme.accentGold : theme.backgroundSelected)
            Circle()
                .fill(isOn ? theme.background : theme.textSecondary)
                .frame(width: 22, height: 22)
                .padding(2)
                .offset(x: isOn ? 18 : 0)
        }
        .frame(width: 44, height: 26)
        .animation(.easeInOut(duration: 0.15), value: isOn)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityHidden(true)
    }
}

struct RadioIndicator: View {
    let isSelected: Bool

    @Environment(\.palette) private var theme

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? theme.accentGold : theme.textSecondary, lineWidth: 2)
            if isSelected {
                Circle()
                    .fill(theme.accentGold)
                    .frame(width: 10, height: 10)
            }
        }
        .frame(width: 22, height: 22)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
        .accessibilityHidden(true)
    }
}
