import DashboardFeature
import NetworkingInterfaces
import PersistenceInterface
import Swinject
import Testing
@testable import BudgetThuisDemo

/// The composition root registers the shared services for real. The package's graph test uses fakes, so this is what
/// catches a service the app forgot to register, or registered under another type: that would stop the app at launch.
@MainActor
struct AppContainerTests {
    @Test("Resolver resolves every shared service")
    func resolverResolvesEverySharedService() {
        let resolver = AppContainer().resolver

        #expect(resolver.resolve((any APIClient).self) != nil)
        #expect(resolver.resolve((any PersistentStorage).self) != nil)
        #expect(resolver.resolve(UsageAPIConfiguration.self) != nil)
    }

    @Test("Dashboard coordinator view init with app container resolver builds dashboard")
    func dashboardCoordinatorViewInitWithAppContainerResolverBuildsDashboard() {
        // Building the coordinator resolves the data layer, so a missing registration stops this test.
        _ = DashboardCoordinatorView(resolver: AppContainer().resolver)
    }
}
