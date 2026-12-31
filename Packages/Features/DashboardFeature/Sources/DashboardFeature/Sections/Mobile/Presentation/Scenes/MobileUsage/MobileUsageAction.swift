enum MobileUsageAction: Sendable {
    case load
    case refresh
    case selectSubscription(MobileSubscription.ID)
    /// The user picked the card of a Bundle of the Selected Subscription.
    case selectBundle(MobileBundle.ID)
    /// The user picked the renewal tile of the Selected Subscription.
    case selectRenewal
}
