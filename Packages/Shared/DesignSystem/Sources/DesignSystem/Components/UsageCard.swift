import SwiftUI

/// White elevated card: icon + title on top, then one usage line (label and value, progress bar, optional status message).
public struct UsageCard: View {
    @Environment(\.theme) private var theme
    private let systemImage: String
    private let title: String
    private let label: String
    private let value: String
    private let progress: Double
    private let style: UsageProgressStyle
    private let statusMessage: String?
    private let accessibilitySummary: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - statusMessage: A text cue for warning states, so state is never conveyed by colour alone.
    ///   - accessibilitySummary: The full VoiceOver sentence for the usage line.
    public init(
        systemImage: String,
        title: String,
        label: String,
        value: String,
        progress: Double,
        style: UsageProgressStyle,
        statusMessage: String? = nil,
        accessibilitySummary: String
    ) {
        self.systemImage = systemImage
        self.title = title
        self.label = label
        self.value = value
        self.progress = progress
        self.style = style
        self.statusMessage = statusMessage
        self.accessibilitySummary = accessibilitySummary
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.l) {
            HStack(spacing: theme.spacing.m) {
                Image(systemName: systemImage)
                    .accessibilityHidden(true)
                Text(title)
                    .textStyle(theme.typography.cardTitle)
                    .accessibilityAddTraits(.isHeader)
            }
            .foregroundStyle(theme.colors.textPrimary)

            usage
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.spacing.l)
        .brandCard()
    }

    private var usage: some View {
        VStack(alignment: .leading, spacing: theme.spacing.s) {
            labelAndValue
            UsageProgressBar(progress: progress, style: style)
            if let statusMessage {
                Text(statusMessage)
                    .textStyle(theme.typography.caption)
                    .foregroundStyle(theme.colors.warningText)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    /// Label and value sit side by side, and stack vertically at accessibility sizes.
    private var labelAndValue: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: theme.spacing.xs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: theme.spacing.s))
        return layout {
            Text(label)
                .textStyle(theme.typography.label)
                .foregroundStyle(theme.colors.textPrimary)
            if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: theme.spacing.s) }
            Text(value)
                .textStyle(theme.typography.value)
                .foregroundStyle(theme.colors.textPrimary)
        }
    }
}

/// Small tile with a title and a prominent value, e.g. "Nieuwe bundels – 23 dagen".
public struct InfoTile: View {
    @Environment(\.theme) private var theme
    private let title: String
    private let value: String
    private let systemImage: String

    public init(title: String, value: String, systemImage: String) {
        self.title = title
        self.value = value
        self.systemImage = systemImage
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.s) {
            Text(title)
                .textStyle(theme.typography.label)
                .foregroundStyle(theme.colors.textPrimary)
            Label {
                Text(value).textStyle(theme.typography.sectionTitle)
            } icon: {
                Image(systemName: systemImage)
            }
            .foregroundStyle(theme.colors.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.spacing.l)
        .brandCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(value)")
    }
}

extension View {
    /// The white elevated card every surface of the brand sits on. It reads the colours and the corner radius from the theme.
    public func brandCard() -> some View {
        modifier(BrandCardModifier())
    }
}

private struct BrandCardModifier: ViewModifier {
    @Environment(\.theme) private var theme

    func body(content: Content) -> some View {
        content.background(
            RoundedRectangle(cornerRadius: theme.radius.card, style: .continuous)
                .fill(theme.colors.surface)
                .shadow(color: theme.colors.shadow.color, radius: 8, x: 0, y: 2)
        )
    }
}
