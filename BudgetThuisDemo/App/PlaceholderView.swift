import SwiftUI
import DesignSystem

/// Shown for everything that is not part of this demo.
struct PlaceholderView: View {
    @Environment(\.theme) private var theme

    var body: some View {
        ScrollView {
            MessageCard(
                systemImage: "hammer",
                title: String(localized: "placeholder.title"),
                message: String(localized: "placeholder.message")
            )
            .padding(theme.spacing.l)
        }
        .background(theme.colors.background)
    }
}
