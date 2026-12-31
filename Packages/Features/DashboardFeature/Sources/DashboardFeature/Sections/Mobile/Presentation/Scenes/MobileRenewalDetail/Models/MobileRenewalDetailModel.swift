import Foundation

/// What the renewal detail screen shows, already turned into display text.
struct MobileRenewalDetailModel: Hashable, Sendable {
    /// The day the Bundles are renewed, e.g. "20 januari 2027".
    let dateText: String
    /// The countdown to that day, e.g. "23 dagen".
    let countdownText: String
    /// What a renewal means for the Customer.
    let infoText: String
}
