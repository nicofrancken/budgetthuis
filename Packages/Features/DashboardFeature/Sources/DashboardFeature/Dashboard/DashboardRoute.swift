import Navigation

/// Where the Dashboard can navigate to.
enum DashboardRoute: Route {
    /// The detail of the Bundle that a usage card shows.
    case mobileBundleDetail(MobileBundle)
    /// The explanation of the renewal tile, for the Subscription that renews on this day.
    case mobileRenewalDetail(renewsAt: CalendarDay)

    var id: Self { self }
}
