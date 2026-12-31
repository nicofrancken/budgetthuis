import Foundation

/// A Subscription as the API describes it.
struct MobileSubscriptionDTO: Decodable, Equatable, Sendable {
    let id: String
    /// Phone number, digits only, e.g. "0612345678".
    let msisdn: String
    /// "yyyy-MM-dd".
    let renewsAt: String
    let bundles: [MobileBundleDTO]
}
