import SwiftUI

public struct Spacing: Sendable, Equatable {
    public var xs: CGFloat
    public var s: CGFloat
    public var m: CGFloat
    public var l: CGFloat
    public var xl: CGFloat

    public var ascending: [CGFloat] { [xs, s, m, l, xl] }

    public static let standard = Spacing(xs: 4, s: 8, m: 12, l: 16, xl: 24)
}

public struct Radius: Sendable, Equatable {
    public var card: CGFloat
    public var banner: CGFloat

    public static let standard = Radius(card: 16, banner: 12)
}
