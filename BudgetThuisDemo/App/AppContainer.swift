import DashboardFeature
import DashboardFeatureMocks
import NetworkingImplementation
import NetworkingInterfaces
import PersistenceImplementation
import PersistenceInterface
import Swinject

/// Composition root: builds the container once, registers the shared services and applies the assembly of each feature.
/// Coordinators receive only the `Resolver`, and only resolve in their `init`: views and view models never see it.
@MainActor
final class AppContainer {
    let resolver: any Resolver

    init() {
        // There is no real backend yet. The mock serves canned JSON through URLSession.
        // Choose a scenario with the launch argument `-mockScenario <normal|nearLimit|unlimited|empty|error|slow>`.
        let scenario = MockScenario.fromLaunchArguments
        let session = MockMobileUsageProtocol.makeSession()
        let apiClient = JSONAPIClient(httpClient: URLSessionHTTPClient(urlSession: session))
        let storage = UserDefaultsPersistentStorage()
        let usageAPIConfiguration = UsageAPIConfiguration(baseURL: MockMobileUsageProtocol.baseURL(for: scenario))

        let container = Container()
        container.register((any APIClient).self) { _ in apiClient }.inObjectScope(.container)
        container.register((any PersistentStorage).self) { _ in storage }.inObjectScope(.container)
        container.register(UsageAPIConfiguration.self) { _ in usageAPIConfiguration }.inObjectScope(.container)
        DashboardAssembly().assemble(container: container)

        resolver = container
    }
}
