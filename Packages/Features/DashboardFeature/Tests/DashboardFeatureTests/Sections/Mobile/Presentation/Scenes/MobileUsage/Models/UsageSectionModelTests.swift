import Testing
@testable import DashboardFeature

struct UsageSectionModelTests {
    @Test("Id returns bundle type of card")
    func idReturnsBundleTypeOfCard() {
        let sections = Environment().makeSut(bundles: [makeBundle(.data, used: 1, limit: 2), makeBundle(.calling, used: 1, limit: 2)])
        #expect(sections.map(\.id) == [.data, .calling])
    }
}

private struct Environment {
    /// The cards the overview shows for one Subscription with these Bundles.
    func makeSut(bundles: [MobileBundle]) -> [UsageSectionModel] {
        let subscription = makeSubscription(bundles: bundles)
        return MobileUsageModelMapper().map(MobileUsageData(subscriptions: [subscription]), selected: subscription).selected.sections
    }
}
