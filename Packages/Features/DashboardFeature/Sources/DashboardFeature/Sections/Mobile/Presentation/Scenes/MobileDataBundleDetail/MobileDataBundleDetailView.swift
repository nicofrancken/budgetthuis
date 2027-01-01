import DesignSystem
import Foundation
import SwiftUI
import Localization

/// The detail screen of a data Bundle: the total of its usage card and the usage per day that adds up to it.
struct MobileDataBundleDetailView: View {
    @Environment(\.theme) private var theme
    private let detail: MobileBundle

    init(detail: MobileBundle) {
        self.detail = detail
    }

    var body: some View {
        ScrollView {
            VStack(spacing: theme.spacing.l) {
                if detail.dailyUsage.isEmpty {
                    MessageCard(
                        systemImage: "cellularbars",
                        title: localized("detail.empty.title"),
                        message: localized("detail.empty.message")
                    )
                } else {
                    InfoTile(title: localized("detail.total"), value: detail.totalText(), systemImage: "cellularbars")
                    days
                }
            }
            .padding(theme.spacing.l)
        }
        .background(theme.colors.background)
        .navigationTitle(localized("usage.card.data.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var days: some View {
        let days = detail.dailyUsageMostRecentFirst
        return VStack(spacing: 0) {
            ForEach(days) { day in
                HStack {
                    Text(day.dateText())
                    Spacer()
                    Text(day.valueText(unit: detail.unit))
                }
                .textStyle(theme.typography.label)
                .foregroundStyle(theme.colors.textPrimary)
                .padding(.vertical, theme.spacing.s)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(day.accessibilityText(unit: detail.unit))

                if day.id != days.last?.id {
                    Divider()
                }
            }
        }
        .padding(theme.spacing.l)
        .brandCard()
    }
}
