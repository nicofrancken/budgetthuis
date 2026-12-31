import Foundation
import Testing
@testable import DashboardFeature

struct MobileUsageDataMapperTests {
    private let sut = Environment().makeSut()

    @Test func mapsAllSubscriptionsInOrder() {
        #expect(sut.map(makeUsageDTO(["a", "b", "c"])).subscriptions.map(\.id) == ["a", "b", "c"])
    }

    @Test func dropsOnlyTheSubscriptionsThatCannotBeMapped() {
        let dto = MobileUsageDataDTO(subscriptions: [
            makeSubscriptionDTO(id: "good"),
            makeSubscriptionDTO(id: "bad-date", renewsAt: "nope"),
            makeSubscriptionDTO(id: "bad-bundles", bundles: [makeBundleDTO(kind: "tv")]),
        ])
        #expect(sut.map(dto).subscriptions.map(\.id) == ["good"])
    }

    @Test func noSubscriptionsMapToNoSubscriptions() {
        #expect(sut.map(MobileUsageDataDTO(subscriptions: [])).subscriptions.isEmpty)
    }
}

private struct Environment {
    func makeSut() -> MobileUsageDataMapper {
        MobileUsageDataMapper()
    }
}
