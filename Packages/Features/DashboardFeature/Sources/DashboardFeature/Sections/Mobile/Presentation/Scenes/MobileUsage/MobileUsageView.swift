import DesignSystem
import SwiftUI
import Localization

struct MobileUsageView<ViewModel: MobileUsageViewModeling>: View {
    @Environment(\.theme) private var theme
    private let viewModel: ViewModel

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(viewModel: ViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        ScrollView {
            VStack(spacing: theme.spacing.l) {
                content
            }
            .padding(theme.spacing.l)
        }
        .background(theme.colors.background)
        .refreshable { await viewModel.perform(.refresh) }
        .task { await viewModel.perform(.load) }
    }

    @ViewBuilder
    private var content: some View {
        let state = viewModel.state
        switch state.phase {
        case .loading:
            overviewTitle
            SkeletonCard(accessibilityLabel: localized("loading.a11y"))
            SkeletonCard(accessibilityLabel: localized("loading.a11y"))
        case .empty:
            if let error = state.error {
                MessageCard(
                    systemImage: "wifi.exclamationmark",
                    title: localized("error.title"),
                    message: error,
                    actionTitle: localized("error.retry"),
                    action: { Task { await viewModel.perform(.load) } }
                )
            } else {
                MessageCard(
                    systemImage: "simcard",
                    title: localized("empty.title"),
                    message: localized("empty.message")
                )
            }
        case .loaded(let overview):
            if state.error != nil {
                ErrorBanner(message: localized("error.banner"))
            }
            
            buildOverview(of: overview)
        }
    }

    private var overviewTitle: some View {
        Text(localized("overview.title"))
            .textStyle(theme.typography.sectionTitle)
            .foregroundStyle(theme.colors.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private func buildOverview(of overview: MobileUsageOverviewModel) -> some View {
        subscriptionHeader(overview: overview)

        ForEach(overview.selected.sections) { section in
            Button {
                Task { await viewModel.perform(.selectBundle(section.bundleID)) }
            } label: {
                UsageCard(
                    systemImage: section.systemImage,
                    title: section.title,
                    label: section.label,
                    value: section.value,
                    progress: section.progress,
                    style: section.style,
                    statusMessage: section.statusMessage,
                    accessibilitySummary: section.accessibilitySummary
                )
            }
            .buttonStyle(.plain)
        }

        Button {
            Task { await viewModel.perform(.selectRenewal) }
        } label: {
            InfoTile(
                title: localized("renewal.title"),
                value: overview.selected.renewalText,
                systemImage: "calendar"
            )
        }
        .buttonStyle(.plain)
    }

    private func subscriptionHeader(overview: MobileUsageOverviewModel) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: theme.spacing.s))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: theme.spacing.s))
        let number = overview.selected.phoneNumber
        return layout {
            overviewTitle
            if overview.choices.count > 1 {
                DropdownChip(title: number, accessibilityLabel: localized("subscription.picker.a11y")) {
                    ForEach(overview.choices) { choice in
                        Button {
                            Task { await viewModel.perform(.selectSubscription(choice.id)) }
                        } label: {
                            Text(choice.phoneNumber)
                        }
                    }
                }
            } else {
                Text(number)
                    .textStyle(theme.typography.value)
                    .foregroundStyle(theme.colors.textPrimary)
            }
        }
    }
}
