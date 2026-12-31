import SwiftUI

/// Card for empty and error screens, with an optional action button.
public struct MessageCard: View {
    @Environment(\.theme) private var theme
    private let systemImage: String
    private let title: String
    private let message: String
    private let actionTitle: String?
    private let action: (() -> Void)?

    public init(
        systemImage: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.m) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(theme.colors.textPrimary)
                .accessibilityHidden(true)
            Text(title)
                .textStyle(theme.typography.sectionTitle)
                .foregroundStyle(theme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .textStyle(theme.typography.label)
                .foregroundStyle(theme.colors.textSecondary)
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .textStyle(theme.typography.value)
                        .foregroundStyle(theme.colors.onBrand)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, theme.spacing.s)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.colors.brand.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.spacing.l)
        .brandCard()
    }
}

/// Inline banner shown above stale content when a refresh failed.
public struct ErrorBanner: View {
    @Environment(\.theme) private var theme
    private let message: String

    public init(message: String) {
        self.message = message
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: theme.spacing.s) {
            Image(systemName: "exclamationmark.triangle.fill")
                .accessibilityHidden(true)
            Text(message)
                .textStyle(theme.typography.caption)
        }
        .foregroundStyle(theme.colors.warningText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.spacing.m)
        .background(
            RoundedRectangle(cornerRadius: theme.radius.banner, style: .continuous)
                .fill(theme.colors.warningFill.opacity(0.18))
        )
        .accessibilityElement(children: .combine)
    }
}

/// Placeholder card shown while the first load is in flight.
/// Pulses gently, and stays static when Reduce Motion is on.
public struct SkeletonCard: View {
    @Environment(\.theme) private var theme
    private let accessibilityLabel: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDimmed = false

    public init(accessibilityLabel: String) {
        self.accessibilityLabel = accessibilityLabel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.l) {
            bar(width: 140, height: 18)
            HStack {
                bar(width: 110, height: 16)
                Spacer()
                bar(width: 90, height: 16)
            }
            bar(width: nil, height: 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.spacing.l)
        .brandCard()
        .opacity(isDimmed ? 0.55 : 1)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                isDimmed = true
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }

    private func bar(width: CGFloat?, height: CGFloat) -> some View {
        Capsule()
            .fill(theme.colors.track)
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
    }
}
