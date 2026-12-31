import SwiftUI

/// How a progress bar is drawn. Solid styles show real progress; gradient styles mark an
/// Unlimited Bundle (no meaningful progress); `warning` marks a nearly or fully used-up Bundle.
public enum UsageProgressStyle: Sendable, Equatable {
    case green
    case blue
    case greenGradient
    case blueGradient
    case warning
}

public struct UsageProgressBar: View {
    @Environment(\.theme) private var theme
    private let progress: Double
    private let style: UsageProgressStyle

    @ScaledMetric(relativeTo: .body) private var height: CGFloat = 8

    /// - Parameter progress: 0...1. Ignored by the gradient styles, which always fill the bar.
    public init(progress: Double, style: UsageProgressStyle) {
        self.progress = progress
        self.style = style
    }

    public var body: some View {
        Capsule()
            .fill(theme.colors.track)
            .frame(height: height)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(fill)
                        .frame(width: fillWidth(in: proxy.size.width))
                }
            }
            .accessibilityHidden(true)
    }

    private var isGradient: Bool {
        style == .greenGradient || style == .blueGradient
    }

    private func fillWidth(in available: CGFloat) -> CGFloat {
        if isGradient { return available }
        let clamped = min(max(progress, 0), 1)
        guard clamped > 0 else { return 0 }
        // Keep a tiny amount of usage visible as a dot rather than nothing.
        return max(available * clamped, height)
    }

    private var fill: AnyShapeStyle {
        switch style {
        case .green: AnyShapeStyle(theme.colors.dataFill)
        case .blue: AnyShapeStyle(theme.colors.callingFill)
        case .warning: AnyShapeStyle(theme.colors.warningFill)
        case .greenGradient:
            AnyShapeStyle(LinearGradient(colors: [theme.colors.dataFill.color, theme.colors.dataFillSoft.color], startPoint: .leading, endPoint: .trailing))
        case .blueGradient:
            AnyShapeStyle(LinearGradient(colors: [theme.colors.callingFill.color, theme.colors.callingFillSoft.color], startPoint: .leading, endPoint: .trailing))
        }
    }
}
