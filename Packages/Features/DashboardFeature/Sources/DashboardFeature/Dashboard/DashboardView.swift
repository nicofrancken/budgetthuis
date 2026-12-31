import DesignSystem
import Localization
import SwiftUI

enum DashboardSection: Hashable, Sendable, CaseIterable {
    case energy
    case mobile
    case internetAndTV
}

/// The Dashboard tab: greeting header, section strip, and the selected section's content.
struct DashboardView<Destination: View>: View {
    @Environment(\.theme) private var theme
    @ViewBuilder
    private var destinationView: @MainActor @Sendable (DashboardSection) -> Destination
    
    @State private var selection: DashboardSection = .mobile

    init(@ViewBuilder destinationView: @MainActor @Sendable @escaping (DashboardSection) -> Destination) {
        self.destinationView = destinationView
    }

    var body: some View {
        VStack(spacing: 0) {
            AppHeader(
                title: "Budget Thuis",
                accessory: {},
                tabs: {
                    HeaderTabStrip(
                        items: [
                            HeaderTabItem(id: .mobile, title: localized("section.mobile"), systemImages: ["simcard.fill"]),
                            HeaderTabItem(id: .energy, title: localized("section.energy"), systemImages: ["bolt.fill", "drop.fill"]),
                            HeaderTabItem(id: .internetAndTV, title: localized("section.internetAndTV"), systemImages: ["wifi", "tv.fill"]),
                        ],
                        selection: $selection
                    )
                }
            )

            destinationView($selection.wrappedValue)
        }
        .background(theme.colors.background)
        .toolbarVisibility(.hidden, for: .navigationBar)
    }
}
