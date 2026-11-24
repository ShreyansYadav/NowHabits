import SwiftUI
import Observation

// MARK: - App Appearance Mode
enum AppTheme: String, CaseIterable, Identifiable {
    case system = "System Default"
    case light = "Light"
    case dark = "Dark"

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Dynamic Theme & Exclusive Studio Manager
@Observable
@MainActor
final class ThemeManager {
    static let shared = ThemeManager()

    private let customAccentKey = "exclusive.customAccentHex"
    private let customSecondaryKey = "exclusive.customSecondaryHex"
    private let useCustomThemeKey = "exclusive.useCustomTheme"

    var customAccentHex: String {
        didSet { UserDefaults.standard.set(customAccentHex, forKey: customAccentKey) }
    }

    var customSecondaryHex: String {
        didSet { UserDefaults.standard.set(customSecondaryHex, forKey: customSecondaryKey) }
    }

    var isCustomThemeEnabled: Bool {
        didSet { UserDefaults.standard.set(isCustomThemeEnabled, forKey: useCustomThemeKey) }
    }

    private init() {
        self.customAccentHex = UserDefaults.standard.string(forKey: customAccentKey) ?? "#8B5CF6"
        self.customSecondaryHex = UserDefaults.standard.string(forKey: customSecondaryKey) ?? "#EC4899"
        self.isCustomThemeEnabled = UserDefaults.standard.bool(forKey: useCustomThemeKey)
    }

    func activePrimaryAccent(for tier: SubscriptionTier) -> Color {
        guard tier.canUseCustomTheme, isCustomThemeEnabled,
              let color = Color.fromHex(customAccentHex) else {
            return .purple
        }
        return color
    }

    func activeSecondaryAccent(for tier: SubscriptionTier) -> Color {
        guard tier.canUseCustomTheme, isCustomThemeEnabled,
              let color = Color.fromHex(customSecondaryHex) else {
            return .indigo
        }
        return color
    }

    func enforcePlanEntitlements(for tier: SubscriptionTier) {
        if !tier.canUseCustomTheme && isCustomThemeEnabled {
            isCustomThemeEnabled = false
        }
    }
}

// MARK: - Shared Semantic Colors (Dark Mode Adaptive)
public extension Color {
    static let appBackground = Color(.systemGroupedBackground)
    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let hairline = Color.primary.opacity(0.08)
    static let softShadow = Color.black.opacity(0.06)
    static let primaryAccent = Color.purple
    static let secondaryAccent = Color.indigo
}

// MARK: - Reusable Card Style
public struct CardBackground: ViewModifier {
    public init() {}
    public func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.hairline, lineWidth: 1)
            )
            .shadow(color: Color.softShadow, radius: 10, x: 0, y: 6)
    }
}

public extension View {
    func cardStyle() -> some View { modifier(CardBackground()) }
}

// MARK: - Primary Button Modifier
public struct PrimaryButton: ViewModifier {
    let isInverted: Bool
    var tint: Color = .purple
    public init(isInverted: Bool = false, tint: Color = .purple) {
        self.isInverted = isInverted
        self.tint = tint
    }
    public func body(content: Content) -> some View {
        content
            .foregroundStyle(isInverted ? .black : .white)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(isInverted ? Color.white : tint)
            .clipShape(Capsule())
            .shadow(color: (isInverted ? Color.black.opacity(0.12) : tint.opacity(0.28)),
                    radius: 10, x: 0, y: 6)
    }
}

public extension View {
    func primaryButton(inverted: Bool = false, tint: Color = .purple) -> some View {
        modifier(PrimaryButton(isInverted: inverted, tint: tint))
    }
}
