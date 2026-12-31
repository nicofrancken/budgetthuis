import Foundation

public enum MockFixtures {
    public static func json(for scenario: MockScenario) -> String {
        switch scenario {
        case .normal, .slow, .error: normal
        case .nearLimit: nearLimit
        case .unlimited: unlimited
        case .empty: #"{ "customer": { "subscriptions": [] } }"#
        }
    }

    /// Two Subscriptions: one with limited data and unlimited calling, one with limited calling.
    static let normal = """
    { "customer": { "subscriptions": [
      { "id": "sub-1", "msisdn": "0612345678", "renewsAt": "\(renewalDate(daysFromNow: 23))",
        "bundles": [
          { "id": "b-1", "kind": "data", "coverage": "nl_eu", "unit": "MB", "used": 1500, "limit": 7000,
            "dailyUsage": \(dailyUsage([(6, 300), (5, 150), (4, 400), (3, 200), (2, 350), (1, 100)])) },
          { "id": "b-2", "kind": "calling", "coverage": "nl_eu", "unit": "MIN", "used": 120, "limit": null,
            "dailyUsage": \(dailyUsage([(5, 30), (3, 45), (1, 45)])) }
        ] },
      { "id": "sub-2", "msisdn": "0687654321", "renewsAt": "\(renewalDate(daysFromNow: 5))",
        "bundles": [
          { "id": "b-3", "kind": "data", "coverage": "nl_eu", "unit": "MB", "used": 3200, "limit": 5000,
            "dailyUsage": \(dailyUsage([(5, 600), (4, 900), (3, 400), (2, 700), (1, 600)])) },
          { "id": "b-4", "kind": "calling", "coverage": "nl_eu", "unit": "MIN", "used": 120, "limit": 300,
            "dailyUsage": \(dailyUsage([(6, 20), (4, 50), (2, 30), (1, 20)])) }
        ] }
    ] } }
    """

    /// Data at 93%, calling fully used up.
    static let nearLimit = """
    { "customer": { "subscriptions": [
      { "id": "sub-1", "msisdn": "0612345678", "renewsAt": "\(renewalDate(daysFromNow: 1))",
        "bundles": [
          { "id": "b-1", "kind": "data", "coverage": "nl_eu", "unit": "MB", "used": 6500, "limit": 7000,
            "dailyUsage": \(dailyUsage([(4, 1800), (3, 1500), (2, 1200), (1, 1000), (0, 1000)])) },
          { "id": "b-2", "kind": "calling", "coverage": "nl_eu", "unit": "MIN", "used": 300, "limit": 300,
            "dailyUsage": \(dailyUsage([(4, 60), (3, 90), (2, 80), (0, 70)])) }
        ] }
    ] } }
    """

    static let unlimited = """
    { "customer": { "subscriptions": [
      { "id": "sub-1", "msisdn": "0612345678", "renewsAt": "\(renewalDate(daysFromNow: 0))",
        "bundles": [
          { "id": "b-1", "kind": "data", "coverage": "nl_eu", "unit": "MB", "used": 18250, "limit": null,
            "dailyUsage": \(dailyUsage([(4, 5000), (3, 4250), (2, 3500), (1, 3000), (0, 2500)])) },
          { "id": "b-2", "kind": "calling", "coverage": "nl_eu", "unit": "MIN", "used": 120, "limit": null,
            "dailyUsage": \(dailyUsage([(5, 30), (3, 45), (1, 45)])) }
        ] }
    ] } }
    """

    /// The `dailyUsage` JSON of a data Bundle. Each entry is days ago and MB; the entries add up to the Bundle's `used`.
    static func dailyUsage(_ entries: [(daysAgo: Int, used: Int)]) -> String {
        let items = entries.map { entry in
            #"{ "date": "\#(renewalDate(daysFromNow: -entry.daysAgo))", "used": \#(entry.used) }"#
        }
        return "[" + items.joined(separator: ", ") + "]"
    }

    /// Fixtures use relative renewal dates so the countdown always looks sensible.
    static func renewalDate(daysFromNow days: Int) -> String {
        let calendar = Calendar.current
        let date = calendar.date(byAdding: .day, value: days, to: .now) ?? .now
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 2027, parts.month ?? 1, parts.day ?? 1)
    }
}
