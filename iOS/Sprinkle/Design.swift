import SwiftUI

/// Moonlit-nursery identity: a deep indigo night sky, soft lavender moonlight, and
/// one warm gold "coin" accent reserved for money and the fairy-reveal moment.
/// Panels are soft and rounded (a bedtime app, not a ledger) with a gentle glow
/// rather than hard edges.
enum SprinkleColor {
    static let night = Color(light: Color(hex: 0xEFEBFF), dark: Color(hex: 0x121022))
    static let panel = Color(light: Color(hex: 0xF8F6FF), dark: Color(hex: 0x1C1A34))
    static let panelRaised = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0x252245))
    static let ink = Color(light: Color(hex: 0x241F44), dark: Color(hex: 0xF1EEFF))
    static let inkMuted = Color(light: Color(hex: 0x6B6390), dark: Color(hex: 0xA69FCB))
    static let hairline = Color(light: Color(hex: 0xDCD5F5), dark: Color(hex: 0x332F57))

    /// Primary lavender-periwinkle brand tint.
    static let moonlight = Color(light: Color(hex: 0x8C7BE6), dark: Color(hex: 0xA594F5))

    /// Reserved for money: the going-rate figure, payout totals, and the coin itself.
    static let coin = Color(hex: 0xF2B94C)
    static let coinDeep = Color(hex: 0xB9832C)

    static let sparkle = Color(hex: 0xFFF7E4)
    static let skyDeep = Color(hex: 0x171233)
    static let skyTop = Color(hex: 0x2B1F5C)
}

enum SprinkleFont {
    static func title(_ size: CGFloat = 28) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func headline(_ size: CGFloat = 17) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
    static func value(_ size: CGFloat = 20) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func body(_ size: CGFloat = 15) -> Font { .system(size: size, weight: .regular, design: .rounded) }
    static func caption(_ size: CGFloat = 12) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
}

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }

    init(light: Color, dark: Color) {
        self.init(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

/// Soft rounded card — the primary chrome container across Sprinkle.
struct MoonPanel<Content: View>: View {
    var glow: Bool = false
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SprinkleColor.panel)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(glow ? SprinkleColor.coin.opacity(0.55) : SprinkleColor.hairline, lineWidth: 1.25)
            )
    }
}

struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(SprinkleFont.caption())
            .tracking(1.4)
            .foregroundStyle(SprinkleColor.inkMuted)
    }
}

/// Primary CTA — pill-shaped, filled with the moonlight tint (or gold for money actions).
struct PillButtonStyle: ButtonStyle {
    var tint: Color = SprinkleColor.moonlight
    var filled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(SprinkleFont.headline())
            .foregroundStyle(filled ? Color.white : tint)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(filled ? tint : tint.opacity(0.14))
            .clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Attach to any screen with text fields for real tap-anywhere-to-dismiss-keyboard
/// behavior, verified interactively (not just `.scrollDismissesKeyboard`).
struct DismissKeyboardOnTap: ViewModifier {
    func body(content: Content) -> some View {
        content.simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
        )
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View { modifier(DismissKeyboardOnTap()) }
}

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
}
