import Foundation

struct MobileUsageDataMapper {
    private let subscriptionMapper = MobileSubscriptionMapper()

    /// Subscriptions that cannot be mapped are dropped.
    func map(_ dto: MobileUsageDataDTO) -> MobileUsageData {
        MobileUsageData(subscriptions: dto.subscriptions.compactMap(subscriptionMapper.map))
    }
}
