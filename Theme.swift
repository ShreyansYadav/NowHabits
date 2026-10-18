import SwiftUI

// MARK: - Shared Colors
public extension Color {
    static let appBackground = Color(red: 0.98, green: 0.98, blue: 0.99)
    static let cardBackground = Color.white
    static let hairline = Color.black.opacity(0.06)
    static let softShadow = Color.black.opacity(0.06)
    static let primaryAccent = Color.purple
    static let secondaryAccent = Color.indigo
}

// MARK: - Reusable Card Style
public struct CardBackground: ViewModifier {
    public init() {}
    public func body(content: Content) -> some View {
        content
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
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
    public init(isInverted: Bool = false) { self.isInverted = isInverted }
    public func body(content: Content) -> some View {
        content
            .foregroundStyle(isInverted ? .black : .white)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(isInverted ? Color.white : Color.primaryAccent)
            .clipShape(Capsule())
            .shadow(color: (isInverted ? Color.black.opacity(0.12) : Color.primaryAccent.opacity(0.25)),
                    radius: 10, x: 0, y: 6)
    }
}

public extension View {
    func primaryButton(inverted: Bool = false) -> some View { modifier(PrimaryButton(isInverted: inverted)) }
}
