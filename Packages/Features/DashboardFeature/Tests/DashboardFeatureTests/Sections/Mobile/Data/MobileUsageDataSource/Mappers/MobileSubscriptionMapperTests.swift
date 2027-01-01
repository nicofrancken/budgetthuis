import Foundation
import Testing
@testable import DashboardFeature

struct MobileSubscriptionMapperTests {
    private let sut = Environment().makeSut()

    @Test("Map with valid subscription returns subscription with renewal day")
    func mapWithValidSubscriptionReturnsSubscriptionWithRenewalDay() {
        let subscription = sut.map(makeSubscriptionDTO(id: "s", renewsAt: "2027-03-09"))
        #expect(subscription?.id == "s")
        #expect(subscription?.msisdn == "0612345678")
        #expect(subscription?.renewsAt == CalendarDay(year: 2027, month: 3, day: 9))
        #expect(subscription?.bundles.count == 1)
    }

    @Test("Map for each invalid renewal date returns nil", arguments: ["", "tomorrow", "2027-01", "2027/01/20", "20-01-2027x"])
    func mapForEachInvalidRenewalDateReturnsNil(renewsAt: String) {
        #expect(sut.map(makeSubscriptionDTO(renewsAt: renewsAt)) == nil)
    }

    @Test("Map with unknown bundles returns subscription with recognised bundles only")
    func mapWithUnknownBundlesReturnsSubscriptionWithRecognisedBundlesOnly() {
        let dto = makeSubscriptionDTO(bundles: [makeBundleDTO(id: "1"), makeBundleDTO(id: "2", kind: "roaming"), makeBundleDTO(id: "3", coverage: "world")])
        #expect(sut.map(dto)?.bundles.map(\.id) == ["1"])
    }

    @Test("Map without recognised bundles returns nil")
    func mapWithoutRecognisedBundlesReturnsNil() {
        #expect(sut.map(makeSubscriptionDTO(bundles: [makeBundleDTO(kind: "tv")])) == nil)
        #expect(sut.map(makeSubscriptionDTO(bundles: [])) == nil)
    }
}

private struct Environment {
    func makeSut() -> MobileSubscriptionMapper {
        MobileSubscriptionMapper()
    }
}
