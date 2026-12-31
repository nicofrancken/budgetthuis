import Foundation

/// Everything the Mobiel screen shows: all Subscriptions of the Customer.
struct MobileUsageData: Equatable, Sendable {
    let subscriptions: [MobileSubscription]
    
    init(subscriptions: [MobileSubscription]) {
        self.subscriptions = subscriptions
    }
}
