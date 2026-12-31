import Foundation
@testable import DashboardFeature

func makeBundle(
    _ bundleType: MobileBundleType = .data,
    used: Int,
    limit: Int?,
    dailyUsage: [MobileBundleDailyUsage] = [],
    id: String = UUID().uuidString
) -> MobileBundle {
    MobileBundle(
        id: id,
        bundleType: bundleType,
        coverage: .nlEU,
        unit: bundleType == .data ? .mb : .min,
        used: used,
        limit: limit,
        dailyUsage: dailyUsage
    )
}

func makeSubscription(id: String = "sub-1", renewsAt: CalendarDay = CalendarDay(year: 2027, month: 1, day: 20), bundles: [MobileBundle]? = nil) -> MobileSubscription {
    MobileSubscription(
        id: id,
        msisdn: "0612345678",
        renewsAt: renewsAt,
        bundles: bundles ?? [makeBundle(used: 1500, limit: 7000)]
    )
}

/// One Subscription with these Bundles.
func makeUsageData(bundles: [MobileBundle]) -> MobileUsageData {
    MobileUsageData(subscriptions: [makeSubscription(bundles: bundles)])
}

func makeData(_ ids: [String] = ["sub-1"]) -> MobileUsageData {
    MobileUsageData(subscriptions: ids.map { makeSubscription(id: $0) })
}

// MARK: - DTOs

func makeBundleDTO(
    id: String = "b-1",
    kind: String = "data",
    coverage: String = "nl_eu",
    unit: String? = nil,
    used: Int = 1500,
    limit: Int? = 7000,
    dailyUsage: [MobileBundleDailyUsageDTO]? = nil
) -> MobileBundleDTO {
    MobileBundleDTO(id: id, kind: kind, coverage: coverage, unit: unit ?? (kind == "calling" ? "MIN" : "MB"), used: used, limit: limit, dailyUsage: dailyUsage)
}

func makeSubscriptionDTO(id: String = "sub-1", renewsAt: String = "2027-01-20", bundles: [MobileBundleDTO]? = nil) -> MobileSubscriptionDTO {
    MobileSubscriptionDTO(id: id, msisdn: "0612345678", renewsAt: renewsAt, bundles: bundles ?? [makeBundleDTO(id: "\(id)-data")])
}

func makeUsageDTO(_ ids: [String] = ["sub-1"]) -> MobileUsageDataDTO {
    MobileUsageDataDTO(subscriptions: ids.map { makeSubscriptionDTO(id: $0) })
}

/// What the mappers make of a DTO. Tests use it as the expected domain value.
func mapped(_ dto: MobileUsageDataDTO) -> MobileUsageData {
    MobileUsageDataMapper().map(dto)
}
