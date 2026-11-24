import SwiftUI

extension Color {
    /// Returns a 6-digit hex string (with leading '#') representing the color in RGB,
    /// ignoring alpha. Returns nil if components cannot be extracted.
    func toHex() -> String? {
        guard let components = self.rgbaComponents else { return nil }
        return String(format: "#%02X%02X%02X", components.red, components.green, components.blue)
    }

    /// Returns a 6-digit hex string (with leading '#') representing the color in RGB,
    /// ignoring alpha. Returns "#000000" if components cannot be extracted.
    func toHexString() -> String {
        return toHex() ?? "#000000"
    }

    /// Creates a Color from a 6-digit hex string (with or without leading '#').
    /// Returns nil if the string is not a valid hex color.
    static func fromHexString(_ hex: String) -> Color? {
        var hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if hexString.hasPrefix("#") {
            hexString.removeFirst()
        }
        guard hexString.count == 6,
              let hexValue = Int(hexString, radix: 16) else {
            return nil
        }
        let red = Double((hexValue >> 16) & 0xFF) / 255
        let green = Double((hexValue >> 8) & 0xFF) / 255
        let blue = Double(hexValue & 0xFF) / 255
        return Color(red: red, green: green, blue: blue)
    }

    /// Backward-compatible alias for fromHexString(_:) used elsewhere in the codebase.
    static func fromHex(_ hex: String) -> Color? {
        return fromHexString(hex)
    }

    /// Failable initializer from 6-digit hex strings (with or without '#').
    init?(hex: String) {
        if let color = Color.fromHexString(hex) {
            self = color
        } else {
            return nil
        }
    }
    
    // MARK: - Private helpers
    
    /// Extracts RGBA components as Ints (0-255), or nil if unavailable.
    private var rgbaComponents: (red: Int, green: Int, blue: Int, alpha: Int)? {
        #if os(iOS) || os(watchOS) || os(tvOS)
        var uiColor: UIColor
        if #available(iOS 14.0, watchOS 7.0, tvOS 14.0, *) {
            uiColor = UIColor(self)
        } else {
            // Fallback for earlier versions - use a known method
            return nil
        }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard uiColor.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return (Self.clampTo255(r), Self.clampTo255(g), Self.clampTo255(b), Self.clampTo255(a))
        #elseif os(macOS)
        var nsColor: NSColor
        if #available(macOS 11.0, *) {
            nsColor = NSColor(self)
        } else {
            return nil
        }
        nsColor = nsColor.usingColorSpace(.deviceRGB) ?? nsColor
        guard let r = nsColor.redComponent as CGFloat?,
              let g = nsColor.greenComponent as CGFloat?,
              let b = nsColor.blueComponent as CGFloat?,
              let a = nsColor.alphaComponent as CGFloat? else {
            return nil
        }
        return (Self.clampTo255(r), Self.clampTo255(g), Self.clampTo255(b), Self.clampTo255(a))
        #else
        return nil
        #endif
    }
    
    /// Clamps a CGFloat (0...1) to 0...255 Int.
    private static func clampTo255(_ value: CGFloat) -> Int {
        let clamped = min(max(value, 0), 1)
        return Int(clamped * 255)
    }
}
