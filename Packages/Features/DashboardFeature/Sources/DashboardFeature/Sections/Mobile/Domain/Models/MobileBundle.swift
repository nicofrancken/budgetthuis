import Foundation

/// A Bundle of a Subscription. Named `MobileBundle` in code because `Bundle` is Foundation's.
struct MobileBundle: Hashable, Sendable, Identifiable {
    let id: String
    let bundleType: MobileBundleType
    let coverage: MobileBundleCoverage
    let unit: MobileBundleUnit
    let used: Int
    /// `nil` means Unlimited.
    let limit: Int?
    /// The usage per day. It adds up to `used` when the API reports it; empty when it does not.
    let dailyUsage: [MobileBundleDailyUsage]

    var isUnlimited: Bool { limit == nil }

    init(
        id: String,
        bundleType: MobileBundleType,
        coverage: MobileBundleCoverage,
        unit: MobileBundleUnit,
        used: Int,
        limit: Int?,
        dailyUsage: [MobileBundleDailyUsage]
    ) {
        self.id = id
        self.bundleType = bundleType
        self.coverage = coverage
        self.unit = unit
        self.used = used
        self.limit = limit
        self.dailyUsage = dailyUsage
    }
}
