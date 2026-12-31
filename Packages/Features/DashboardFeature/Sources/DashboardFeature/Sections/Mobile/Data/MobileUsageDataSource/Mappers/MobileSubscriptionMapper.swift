import Foundation

struct MobileSubscriptionMapper {
    private let bundleMapper = MobileBundleMapper()

    /// `nil` when the renewal date is not a valid day, or when no Bundle of the Subscription is recognised.
    func map(_ dto: MobileSubscriptionDTO) -> MobileSubscription? {
        guard let renewsAt = CalendarDay(isoString: dto.renewsAt) else { return nil }
        let bundles = dto.bundles.compactMap(bundleMapper.map)
        guard !bundles.isEmpty else { return nil }

        return MobileSubscription(id: dto.id, msisdn: dto.msisdn, renewsAt: renewsAt, bundles: bundles)
    }
}
