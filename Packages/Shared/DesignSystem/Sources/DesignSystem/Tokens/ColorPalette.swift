import SwiftUI

/// Semantic color roles of the Budget Thuis brand. Values are sampled from the Budget Thuis app-store screenshots.
/// The design system is light-only for now; components only use these roles, so a dark palette can be added as another
/// `Theme` without touching any component.
public struct ColorPalette: Sendable, Equatable {
    /// Signature mint green: header, data bars, selected tab tint.
    public var brand: ColorToken
    /// Text and icons placed on `brand`.
    public var onBrand: ColorToken

    public var background: ColorToken
    public var surface: ColorToken
    public var track: ColorToken

    public var textPrimary: ColorToken
    public var textSecondary: ColorToken

    /// Fill for limited Data Bundles.
    public var dataFill: ColorToken
    public var dataFillSoft: ColorToken
    /// Fill for limited Calling Bundles.
    public var callingFill: ColorToken
    public var callingFillSoft: ColorToken
    /// Fill for bundles that are nearly or fully used up.
    public var warningFill: ColorToken
    /// Warning colour that is dark enough for text on `surface` (WCAG AA).
    public var warningText: ColorToken

    /// The soft shadow under every elevated surface.
    public var shadow: ColorToken
}

extension ColorPalette {
    public static let standard = ColorPalette(
        brand: ColorToken(hex: 0x70D899),
        onBrand: ColorToken(hex: 0x000000),
        background: ColorToken(hex: 0xFAFAFA),
        surface: ColorToken(hex: 0xFFFFFF),
        track: ColorToken(hex: 0xEAEAEA),
        textPrimary: ColorToken(hex: 0x0A0A0A),
        textSecondary: ColorToken(hex: 0x4A4A4A),
        dataFill: ColorToken(hex: 0x70D899),
        dataFillSoft: ColorToken(hex: 0xC9F0DA),
        callingFill: ColorToken(hex: 0x4DB8F5),
        callingFillSoft: ColorToken(hex: 0xBFE5FB),
        warningFill: ColorToken(hex: 0xF18A61),
        warningText: ColorToken(hex: 0xB04A1A),
        shadow: ColorToken(hex: 0x000000, opacity: 0.08)
    )
}
