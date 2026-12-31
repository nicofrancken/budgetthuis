import DesignSystem

struct UsageSectionModel: Identifiable, Equatable {
    let bundleType: MobileBundleType
    let title: String
    let systemImage: String
    let label: String
    let value: String
    let progress: Double
    let style: UsageProgressStyle
    let statusMessage: String?
    let accessibilitySummary: String
    /// The Bundle this card shows, which the screen reports when the user picks the card.
    let bundleID: MobileBundle.ID

    var id: MobileBundleType { bundleType }
}
