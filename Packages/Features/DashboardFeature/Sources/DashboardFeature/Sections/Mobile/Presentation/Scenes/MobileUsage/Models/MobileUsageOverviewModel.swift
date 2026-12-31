/// Everything the Mobiel screen shows, already turned into display text: the view only lays it out. It holds the Selected
/// Subscription in full and the others only as far as the picker needs them, so selecting another one builds a new model.
struct MobileUsageOverviewModel: Equatable, Sendable {
    /// One per mobile Subscription of the Customer, in the order of the API: what the picker offers.
    let choices: [Choice]
    /// The Selected Subscription, with its cards and its renewal.
    let selected: Subscription

    struct Choice: Identifiable, Equatable, Sendable {
        let id: MobileSubscription.ID
        /// The phone number as the brand shows it, for example "06 - 12 34 56 78".
        let phoneNumber: String
    }

    struct Subscription: Identifiable, Equatable, Sendable {
        let id: MobileSubscription.ID
        /// The phone number as the brand shows it, for example "06 - 12 34 56 78".
        let phoneNumber: String
        /// One card per Bundle type, data first.
        let sections: [UsageSectionModel]
        /// The renewal countdown, for example "23 dagen".
        let renewalText: String
    }
}
