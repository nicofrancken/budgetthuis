import Foundation

/// What the detail screen of a Bundle shows: the total of the card and the usage per day that adds up to it,
/// already turned into display text.
struct MobileBundleDetailModel: Hashable, Sendable {
    struct Day: Hashable, Sendable, Identifiable {
        /// The ISO date of the day, e.g. "2027-01-03".
        let id: String
        /// "wo 3 jan".
        let dateText: String
        /// "400 MB" or "45 MIN".
        let valueText: String
        /// The spoken form, e.g. "woensdag 3 januari, 400 MB".
        let accessibilityText: String
    }

    /// "1.500 MB" or "120 MIN", the same number the usage card shows.
    let totalText: String
    /// The most recent day first. Empty when the Bundle reports no usage per day.
    let days: [Day]
}
