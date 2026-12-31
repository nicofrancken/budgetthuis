import Foundation

/// All Subscriptions of the Customer, as the data sources deliver and store them.
struct MobileUsageDataDTO: Decodable, Equatable, Sendable {
    let subscriptions: [MobileSubscriptionDTO]
}
