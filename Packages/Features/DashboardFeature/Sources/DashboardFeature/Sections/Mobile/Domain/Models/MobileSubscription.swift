import Foundation

struct MobileSubscription: Equatable, Sendable, Identifiable {
    let id: String
    /// Phone number, digits only, e.g. "0612345678".
    let msisdn: String
    let renewsAt: CalendarDay
    /// In the order of the API: the card of a Bundle type shows the first Bundle of that type.
    let bundles: [MobileBundle]
    /// The same Bundles by their id, for looking one up. When the API repeats an id, the first Bundle wins, as it does in `bundles`.
    let bundlesByID: [MobileBundle.ID: MobileBundle]

    init(id: String, msisdn: String, renewsAt: CalendarDay, bundles: [MobileBundle]) {
        self.id = id
        self.msisdn = msisdn
        self.renewsAt = renewsAt
        self.bundles = bundles
        bundlesByID = Dictionary(bundles.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }
}
