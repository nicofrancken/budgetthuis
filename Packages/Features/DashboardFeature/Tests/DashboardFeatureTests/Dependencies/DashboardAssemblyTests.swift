import Foundation
import NetworkingInterfaces
import PersistenceInterface
import Swinject
import Testing
@testable import DashboardFeature

/// The graph test of the Dashboard's assemblies: the compiler does not check a container, so this does. Every
/// registration has to resolve when the app has registered its shared services.
@MainActor
struct DashboardAssemblyTests {
    @Test("Assemble with shared services resolves every mobile section registration")
    func assembleWithSharedServicesResolvesEveryMobileSectionRegistration() {
        let resolver = makeAssembledContainer()

        #expect(resolver.resolve((any MobileUsageDataSource).self) != nil)
        #expect(resolver.resolve((any MobileSubscriptionSelectionDataSource).self) != nil)
        #expect(resolver.resolve((any MobileUsageRepository).self) != nil)
    }

    @Test("Assemble does not register shared services")
    func assembleDoesNotRegisterSharedServices() {
        let container = Container()
        DashboardAssembly().assemble(container: container)

        #expect(container.resolve((any APIClient).self) == nil)
        #expect(container.resolve((any PersistentStorage).self) == nil)
        #expect(container.resolve(UsageAPIConfiguration.self) == nil)
    }
}

/// A container the way the app builds it, with fakes for the shared services.
@MainActor
func makeAssembledContainer(
    apiClient: any APIClient = APIClientMock(),
    storage: any PersistentStorage = PersistentStorageMock(),
    baseURL: URL = URL(string: "https://example.invalid/mock")!
) -> Container {
    let container = Container()
    container.register((any APIClient).self) { _ in apiClient }
    container.register((any PersistentStorage).self) { _ in storage }
    container.register(UsageAPIConfiguration.self) { _ in UsageAPIConfiguration(baseURL: baseURL) }
    DashboardAssembly().assemble(container: container)
    return container
}
