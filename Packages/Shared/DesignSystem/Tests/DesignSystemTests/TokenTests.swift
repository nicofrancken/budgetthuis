import SwiftUI
import Testing
@testable import DesignSystem

@Suite("Color contrast")
struct ColorContrastTests {
    /// Text and icon colors with every background they are drawn on, as the components use them.
    private func pairs(_ palette: ColorPalette) -> [(name: String, foreground: ColorToken, background: ColorToken)] {
        // The error banner lays a translucent warning fill over the screen background.
        let banner = palette.warningFill.withOpacity(0.18).composited(over: palette.background)
        return [
            ("textPrimary on background", palette.textPrimary, palette.background),
            ("textPrimary on surface", palette.textPrimary, palette.surface),
            ("textPrimary on brand", palette.textPrimary, palette.brand),
            ("textSecondary on background", palette.textSecondary, palette.background),
            ("textSecondary on surface", palette.textSecondary, palette.surface),
            ("onBrand on brand", palette.onBrand, palette.brand),
            ("onBrand on surface", palette.onBrand, palette.surface),
            ("warningText on surface", palette.warningText, palette.surface),
            ("warningText on banner", palette.warningText, banner),
        ]
    }

    @Test("Contrast ratio for every text color on its background returns at least WCAGAA")
    func contrastRatioForEveryTextColorOnItsBackgroundReturnsAtLeastWCAGAA() {
        for pair in pairs(ColorPalette.standard) {
            let ratio = pair.foreground.contrastRatio(against: pair.background)
            #expect(ratio >= 4.5, "\(pair.name) has contrast \(ratio)")
        }
    }

    @Test("Contrast ratio with WCAG reference colors returns reference values")
    func contrastRatioWithWCAGReferenceColorsReturnsReferenceValues() {
        let black = ColorToken(hex: 0x000000)
        let white = ColorToken(hex: 0xFFFFFF)
        #expect(abs(black.contrastRatio(against: white) - 21) < 0.001)
        #expect(abs(white.contrastRatio(against: black) - 21) < 0.001)
        #expect(abs(white.contrastRatio(against: white) - 1) < 0.001)
        // #767676 on white is the well-known smallest grey that passes AA.
        #expect(ColorToken(hex: 0x767676).contrastRatio(against: white) >= 4.5)
        #expect(ColorToken(hex: 0x777777).contrastRatio(against: white) < 4.54)
    }

    @Test("Composited over with translucent color returns opaque color")
    func compositedOverWithTranslucentColorReturnsOpaqueColor() {
        let half = ColorToken(hex: 0x000000, opacity: 0.5).composited(over: ColorToken(hex: 0xFFFFFF))
        #expect(abs(half.red - 0.5) < 0.001)
        #expect(half.opacity == 1)
    }
}

@Suite("Tokens")
struct TokenTests {
    @Test("Theme scales grow from smallest to largest step")
    func themeScalesGrowFromSmallestToLargestStep() {
        let theme = Theme.standard
        #expect(theme.spacing.ascending == theme.spacing.ascending.sorted())
        #expect(Set(theme.spacing.ascending).count == theme.spacing.ascending.count)
        #expect(theme.radius.banner < theme.radius.card)
    }

    @Test("init with hex returns RGB components and full opacity")
    func initWithHexReturnsRGBComponentsAndFullOpacity() {
        let token = ColorToken(hex: 0x70D899)
        #expect(abs(token.red - 0x70 / 255.0) < 0.0001)
        #expect(abs(token.green - 0xD8 / 255.0) < 0.0001)
        #expect(abs(token.blue - 0x99 / 255.0) < 0.0001)
        #expect(token.opacity == 1)
    }

    @Test("Typography standard returns condensed tight headings with only display uppercase")
    func typographyStandardReturnsCondensedTightHeadingsWithOnlyDisplayUppercase() {
        let typography = Typography.standard
        #expect(typography.display.isUppercase)
        #expect(typography.all.filter(\.isUppercase).count == 1)
        #expect(typography.display.width == .condensed)
        #expect(typography.sectionTitle.width == .condensed)
        #expect(typography.display.tracking < typography.sectionTitle.tracking)
        #expect(typography.cardTitle == typography.label)
    }
}
