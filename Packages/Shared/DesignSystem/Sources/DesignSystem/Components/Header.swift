import SwiftUI

/// Green screen header with a big greeting, an optional accessory and a tab strip below.
public struct AppHeader<Accessory: View, Tabs: View>: View {
    @Environment(\.theme) private var theme
    private let title: String
    private let accessory: Accessory
    private let tabs: Tabs

    public init(
        title: String,
        @ViewBuilder accessory: () -> Accessory,
        @ViewBuilder tabs: () -> Tabs
    ) {
        self.title = title
        self.accessory = accessory()
        self.tabs = tabs()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.m) {
            HStack(alignment: .top, spacing: theme.spacing.m) {
                Text(title)
                    .textStyle(theme.typography.display)
                    .foregroundStyle(theme.colors.onBrand)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                accessory
            }
            .padding(.horizontal, theme.spacing.l)
            .padding(.top, theme.spacing.s)

            tabs
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // The header is pinned, so it stops growing at AX1; otherwise it would swallow the screen
        // at the largest sizes. Everything that scrolls keeps scaling.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(theme.colors.brand.color.ignoresSafeArea(edges: .top))
    }
}

/// Round white icon button in the header corner.
public struct HeaderIconButton: View {
    @Environment(\.theme) private var theme
    private let systemImage: String
    private let accessibilityLabel: String
    private let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 44

    public init(systemImage: String, accessibilityLabel: String, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(theme.colors.onBrand)
                .frame(width: size, height: size)
                .background(Circle().fill(theme.colors.surface))
        }
        .accessibilityLabel(accessibilityLabel)
    }
}

public struct HeaderTabItem<ID: Hashable>: Identifiable {
    public let id: ID
    public let title: String
    public let systemImages: [String]

    public init(id: ID, title: String, systemImages: [String]) {
        self.id = id
        self.title = title
        self.systemImages = systemImages
    }
}

/// Tab strip inside the green header. Equal-width tabs normally, a horizontal scroller at
/// accessibility text sizes so labels never truncate.
public struct HeaderTabStrip<ID: Hashable>: View {
    @Environment(\.theme) private var theme
    private let items: [HeaderTabItem<ID>]
    @Binding private var selection: ID

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(items: [HeaderTabItem<ID>], selection: Binding<ID>) {
        self.items = items
        self._selection = selection
    }

    public var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: theme.spacing.l) {
                    ForEach(items) { tab(for: $0) }
                }
                .padding(.horizontal, theme.spacing.l)
            }
        } else {
            HStack(spacing: 0) {
                ForEach(items) { tab(for: $0).frame(maxWidth: .infinity) }
            }
        }
    }

    private func tab(for item: HeaderTabItem<ID>) -> some View {
        let isSelected = item.id == selection
        return Button {
            selection = item.id
        } label: {
            VStack(spacing: theme.spacing.xs) {
                if !dynamicTypeSize.isAccessibilitySize {
                    HStack(spacing: theme.spacing.xs) {
                        ForEach(item.systemImages, id: \.self) { Image(systemName: $0) }
                    }
                    .accessibilityHidden(true)
                }
                Text(item.title)
                    .textStyle(theme.typography.tab)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(theme.colors.onBrand.opacity(isSelected ? 1 : 0.55))
            .padding(.top, theme.spacing.s)
            .padding(.horizontal, theme.spacing.s)
            .padding(.bottom, theme.spacing.s)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(theme.colors.background)
                    .frame(height: 4)
                    .opacity(isSelected ? 1 : 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Pill that opens a menu, e.g. the phone-number picker.
public struct DropdownChip<Content: View>: View {
    @Environment(\.theme) private var theme
    private let title: String
    private let accessibilityLabel: String
    private let content: Content

    public init(title: String, accessibilityLabel: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.accessibilityLabel = accessibilityLabel
        self.content = content()
    }

    public var body: some View {
        Menu {
            content
        } label: {
            HStack(spacing: theme.spacing.s) {
                Text(title)
                    .textStyle(theme.typography.value)
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(theme.spacing.xs + 2)
                    .background(Circle().fill(.black))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(theme.colors.textPrimary)
        }
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(title)
    }
}
