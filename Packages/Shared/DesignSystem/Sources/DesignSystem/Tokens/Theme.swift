import SwiftUI

/// Every design token in one value. Inject another theme with `.theme(_:)`, read it with `@Environment(\.theme)`.
public struct Theme: Sendable, Equatable {
    public var colors: ColorPalette
    public var typography: Typography
    public var spacing: Spacing
    public var radius: Radius

    public init(
        colors: ColorPalette = .standard,
        typography: Typography = .standard,
        spacing: Spacing = .standard,
        radius: Radius = .standard
    ) {
        self.colors = colors
        self.typography = typography
        self.spacing = spacing
        self.radius = radius
    }

    public static let standard = Theme()
}

extension EnvironmentValues {
    @Entry public var theme: Theme = .standard
}

extension View {
    public func theme(_ theme: Theme) -> some View {
        environment(\.theme, theme)
    }
}
