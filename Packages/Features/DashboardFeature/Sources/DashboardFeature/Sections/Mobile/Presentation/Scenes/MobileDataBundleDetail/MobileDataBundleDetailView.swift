import DesignSystem
import Foundation
import SwiftUI
import Localization

/// The detail screen of a data Bundle: the total of its usage card and the usage per day that adds up to it.
struct MobileDataBundleDetailView: View {
    @Environment(\.theme) private var theme
    private let detail: MobileBundleDetailModel

    init(detail: MobileBundleDetailModel) {
        self.detail = detail
    }

    var body: some View {
        ScrollView {
            VStack(spacing: theme.spacing.l) {
                if detail.days.isEmpty {
                    MessageCard(
                        systemImage: "cellularbars",
                        title: localized("detail.empty.title"),
                        message: localized("detail.empty.message")
                    )
                } else {
                    InfoTile(title: localized("detail.total"), value: detail.totalText, systemImage: "cellularbars")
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
        VStack(spacing: 0) {
            ForEach(detail.days) { day in
                HStack {
                    Text(day.dateText)
                    Spacer()
                    Text(day.valueText)
                }
                .textStyle(theme.typography.label)
                .foregroundStyle(theme.colors.textPrimary)
                .padding(.vertical, theme.spacing.s)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(day.accessibilityText)

                if day.id != detail.days.last?.id {
                    Divider()
                }
            }
        }
        .padding(theme.spacing.l)
        .brandCard()
    }
}
