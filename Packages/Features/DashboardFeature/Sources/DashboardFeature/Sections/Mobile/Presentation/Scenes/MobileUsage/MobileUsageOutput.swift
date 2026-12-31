enum MobileUsageOutput: Sendable {
    /// The user picked the card of a Bundle.
    case onBundleSelected(MobileBundle)
    /// The user picked the renewal tile of the Selected Subscription, which renews on this day.
    case onRenewalSelected(renewsAt: CalendarDay)
}
