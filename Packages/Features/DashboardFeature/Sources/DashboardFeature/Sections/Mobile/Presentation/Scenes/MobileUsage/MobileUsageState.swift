struct MobileUsageState: Equatable, Sendable {
    enum Phase: Equatable, Sendable {
        /// Nothing to show: either no mobile Subscription applies, or the first load failed (see `error`).
        case empty
        case loading
        /// The overview of the Selected Subscription. Selecting another one replaces it.
        case loaded(MobileUsageOverviewModel)
    }

    var phase: Phase
    var error: String?
}
