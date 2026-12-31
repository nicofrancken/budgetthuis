import DesignSystem
import Localization
import SwiftUI

/// Shown for the Sections that are not part of this demo.
struct PlaceholderView: View {
    @Environment(\.theme) private var theme

    var body: some View {
        ScrollView {
            MessageCard(
                systemImage: "hammer",
                title: localized("placeholder.title"),
                message: localized("placeholder.message")
            )
            .padding(theme.spacing.l)
        }
        .background(theme.colors.background)
    }
}
