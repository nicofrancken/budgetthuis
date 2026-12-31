import SwiftUI

/// A text style that scales with Dynamic Type. It carries a system text style, never a point size.
public struct TextStyleToken: Sendable, Equatable {
    public let textStyle: Font.TextStyle
    public let weight: Font.Weight
    public let width: Font.Width?
    public let tracking: CGFloat
    public let isUppercase: Bool

    public init(
        _ textStyle: Font.TextStyle,
        weight: Font.Weight = .regular,
        width: Font.Width? = nil,
        tracking: CGFloat = 0,
        isUppercase: Bool = false
    ) {
        self.textStyle = textStyle
        self.weight = weight
        self.width = width
        self.tracking = tracking
        self.isUppercase = isUppercase
    }

    public var font: Font {
        let font = Font.system(textStyle, weight: weight)
        return width.map { font.width($0) } ?? font
    }
}

/// Text styles of the brand. Every style is built on a system text style, so all of them scale with Dynamic Type
/// (including the accessibility sizes). Headings use the black weight in the condensed width with tight tracking, the
/// closest built-in match for the brand's heavy grotesque headlines.
public struct Typography: Sendable, Equatable {
    /// Greeting and other hero headlines, uppercase.
    public var display: TextStyleToken
    /// Section headings such as "Overzicht".
    public var sectionTitle: TextStyleToken
    /// Card headings such as "Internet verbruik".
    public var cardTitle: TextStyleToken
    /// Row labels.
    public var label: TextStyleToken
    /// Row values and numbers.
    public var value: TextStyleToken
    /// Secondary captions and status messages.
    public var caption: TextStyleToken
    /// Tab labels.
    public var tab: TextStyleToken

    /// All styles, for tests and the gallery.
    public var all: [TextStyleToken] { [display, sectionTitle, cardTitle, label, value, caption, tab] }

    public static let standard = Typography(
        display: TextStyleToken(.largeTitle, weight: .black, width: .condensed, tracking: -1, isUppercase: true),
        sectionTitle: TextStyleToken(.title2, weight: .heavy, width: .condensed, tracking: -0.5),
        cardTitle: TextStyleToken(.body),
        label: TextStyleToken(.body),
        value: TextStyleToken(.body, weight: .semibold),
        caption: TextStyleToken(.footnote),
        tab: TextStyleToken(.footnote, weight: .medium)
    )
}

extension View {
    /// Applies a text style token: font, tracking and casing.
    public func textStyle(_ token: TextStyleToken) -> some View {
        font(token.font)
            .tracking(token.tracking)
            .textCase(token.isUppercase ? .uppercase : nil)
    }
}
