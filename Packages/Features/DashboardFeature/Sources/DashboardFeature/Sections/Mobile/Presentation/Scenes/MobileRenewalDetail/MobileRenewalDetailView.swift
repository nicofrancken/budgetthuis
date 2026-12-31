import DesignSystem
import Foundation
import Localization
import SwiftUI

/// The detail screen of the renewal tile: when the Bundles are renewed, how long that takes and what it means.
///
/// The app presents it full screen, outside a navigation bar, so the screen has its own title and close button.
struct MobileRenewalDetailView: View {
    @Environment(\.theme) private var theme
    private let detail: MobileRenewalDetailModel
    private let onClose: () -> Void

    /// - Parameter onClose: Called when the user taps the close button. The caller decides how the screen goes away.
    init(renewsAt: CalendarDay, onClose: @escaping () -> Void) {
        detail = MobileRenewalDetailModelMapper().map(renewsAt: renewsAt)
        self.onClose = onClose
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(spacing: theme.spacing.l) {
                    InfoTile(title: localized("renewal.detail.date"), value: detail.dateText, systemImage: "calendar")
                    InfoTile(title: localized("renewal.title"), value: detail.countdownText, systemImage: "hourglass")

                    Text(detail.infoText)
                        .textStyle(theme.typography.label)
                        .foregroundStyle(theme.colors.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(theme.spacing.l)
                        .brandCard()
                }
                .padding(theme.spacing.l)
            }
        }
        .background(theme.colors.background)
    }

    private var header: some View {
        HStack(spacing: theme.spacing.s) {
            Text(localized("renewal.title"))
                .textStyle(theme.typography.sectionTitle)
                .foregroundStyle(theme.colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(theme.colors.textPrimary)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(localized("detail.close"))
        }
        .padding(.horizontal, theme.spacing.l)
        .padding(.top, theme.spacing.s)
    }
}
