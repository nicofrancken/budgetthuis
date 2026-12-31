import Foundation

/// A Bundle as the API describes it. Enumerated values stay plain strings so that a value the app doesn't
/// know yet can still be decoded; the mapper decides what to do with it.
struct MobileBundleDTO: Decodable, Equatable, Sendable {
    let id: String
    let kind: String
    let coverage: String
    let unit: String
    let used: Int
    /// `nil` means Unlimited.
    let limit: Int?
    /// The usage per day that adds up to `used`. Absent for Bundles that do not report it.
    let dailyUsage: [MobileBundleDailyUsageDTO]?
}

/// The usage of one day.
struct MobileBundleDailyUsageDTO: Decodable, Equatable, Sendable {
    /// "yyyy-MM-dd".
    let date: String
    let used: Int
}
