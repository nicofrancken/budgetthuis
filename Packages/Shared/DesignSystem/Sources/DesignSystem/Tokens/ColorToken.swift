import SwiftUI

/// An sRGB color with its components kept, so contrast can be computed and tested. Usable directly as a
/// `ShapeStyle`: `.foregroundStyle(theme.colors.textPrimary)`.
public struct ColorToken: Sendable, Equatable {
    public let red: Double
    public let green: Double
    public let blue: Double
    public let opacity: Double

    public init(red: Double, green: Double, blue: Double, opacity: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.opacity = opacity
    }

    /// - Parameter hex: `0xRRGGBB`.
    public init(hex: UInt32, opacity: Double = 1) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    /// The same color with its opacity multiplied by `factor`.
    public func withOpacity(_ factor: Double) -> ColorToken {
        ColorToken(red: red, green: green, blue: blue, opacity: opacity * factor)
    }

    public var color: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }

    /// WCAG relative luminance of the color's RGB (opacity is ignored: composite first).
    public var relativeLuminance: Double {
        func linear(_ component: Double) -> Double {
            component <= 0.03928 ? component / 12.92 : pow((component + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    /// This color drawn over an opaque `background`.
    public func composited(over background: ColorToken) -> ColorToken {
        ColorToken(
            red: red * opacity + background.red * (1 - opacity),
            green: green * opacity + background.green * (1 - opacity),
            blue: blue * opacity + background.blue * (1 - opacity)
        )
    }

    /// WCAG contrast ratio (1...21) of this opaque color against an opaque `background`.
    public func contrastRatio(against background: ColorToken) -> Double {
        let first = relativeLuminance
        let second = background.relativeLuminance
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }
}

extension ColorToken: ShapeStyle {
    public func resolve(in environment: EnvironmentValues) -> Color {
        color
    }
}
