import Foundation
import Testing
@testable import DashboardFeature

struct MobileUsageDataMapperTests {
    private let sut = Environment().makeSut()

    @Test("Map with several subscriptions returns them in order")
    func mapWithSeveralSubscriptionsReturnsThemInOrder() {
        #expect(sut.map(makeUsageDTO(["a", "b", "c"])).subscriptions.map(\.id) == ["a", "b", "c"])
    }

    @Test("Map with unmappable subscriptions returns only mappable subscriptions")
    func mapWithUnmappableSubscriptionsReturnsOnlyMappableSubscriptions() {
        let dto = MobileUsageDataDTO(subscriptions: [
            makeSubscriptionDTO(id: "good"),
            makeSubscriptionDTO(id: "bad-date", renewsAt: "nope"),
            makeSubscriptionDTO(id: "bad-bundles", bundles: [makeBundleDTO(kind: "tv")]),
        ])
        #expect(sut.map(dto).subscriptions.map(\.id) == ["good"])
    }

    @Test("Map with no subscriptions returns no subscriptions")
    func mapWithNoSubscriptionsReturnsNoSubscriptions() {
        #expect(sut.map(MobileUsageDataDTO(subscriptions: [])).subscriptions.isEmpty)
    }
}

private struct Environment {
    func makeSut() -> MobileUsageDataMapper {
        MobileUsageDataMapper()
    }
}
