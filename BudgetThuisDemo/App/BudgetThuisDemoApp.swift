import DesignSystem
import SwiftUI

@main
struct BudgetThuisDemoApp: App {
    @State private var appDependencies = AppContainer()

    var body: some Scene {
        WindowGroup {
            AppView(appDependencies: appDependencies)
                .theme(.standard)
                .preferredColorScheme(.light)
        }
    }
}
