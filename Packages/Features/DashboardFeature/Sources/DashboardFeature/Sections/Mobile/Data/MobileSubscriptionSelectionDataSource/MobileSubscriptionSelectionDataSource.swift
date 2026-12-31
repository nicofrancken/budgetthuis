import Foundation

/// Remembers the Selected Subscription between launches.
///
/// sourcery: AutoMockable
protocol MobileSubscriptionSelectionDataSource: Sendable {
    func loadSelectedSubscriptionID() -> String?
    func saveSelectedSubscriptionID(_ id: String?)
}
