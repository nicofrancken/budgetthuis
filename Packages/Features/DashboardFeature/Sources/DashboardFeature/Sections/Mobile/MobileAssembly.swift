import NetworkingInterfaces
import PersistenceInterface
import Swinject

/// Registers the Mobile Section's data layer. All of it is transient: the only state that has to outlive a screen is the
/// view model, and the Dashboard's coordinator holds that.
struct MobileAssembly: Assembly {
    func assemble(container: Container) {
        container.register((any MobileUsageDataSource).self) { resolver in
            ApiMobileUsageDataSource(
                baseURL: resolver.require(UsageAPIConfiguration.self).baseURL,
                apiClient: resolver.require((any APIClient).self)
            )
        }

        container.register((any MobileSubscriptionSelectionDataSource).self) { resolver in
            UserDefaultsMobileSubscriptionSelectionDataSource(storage: resolver.require((any PersistentStorage).self))
        }

        container.register((any MobileUsageRepository).self) { resolver in
            DefaultMobileUsageRepository(
                mobileUsageDataSource: resolver.require((any MobileUsageDataSource).self),
                mobileSubscriptionSelectionDataSource: resolver.require((any MobileSubscriptionSelectionDataSource).self)
            )
        }
    }
}
