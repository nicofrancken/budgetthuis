import DashboardFeature
import DesignSystem
import SwiftUI

struct AppView: View {
    @Environment(\.theme) private var theme
    let appDependencies: AppContainer

    var body: some View {
        TabView {
            Tab("tab.dashboard", systemImage: "house.fill") {
                DashboardCoordinatorView(resolver: appDependencies.resolver)
            }

            Tab("tab.timeline", systemImage: "calendar") {
                PlaceholderView()
            }
            
            Tab("tab.service", systemImage: "questionmark.bubble.fill") {
                PlaceholderView()
            }
            
            Tab("tab.more", systemImage: "line.3.horizontal") {
                PlaceholderView()
            }
        }
        .tint(theme.colors.brand.color)
    }
}
