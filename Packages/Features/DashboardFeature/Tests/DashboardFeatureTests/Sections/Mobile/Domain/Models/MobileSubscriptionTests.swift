import Testing
@testable import DashboardFeature

struct MobileSubscriptionTests {
    @Test("Bundles by ID returns each bundle by its ID")
    func bundlesByIDReturnsEachBundleByItsID() {
        let data = makeBundle(.data, used: 1, limit: 2, id: "data-1")
        let calling = makeBundle(.calling, used: 3, limit: nil, id: "calling-1")
        let sut = Environment().makeSut(bundles: [data, calling])
        #expect(sut.bundlesByID["data-1"] == data)
        #expect(sut.bundlesByID["calling-1"] == calling)
        #expect(sut.bundlesByID["nope"] == nil)
    }

    @Test("Bundles returns bundles in API order")
    func bundlesReturnsBundlesInAPIOrder() {
        let ids = ["c", "a", "b"]
        let sut = Environment().makeSut(bundles: ids.map { makeBundle(.data, used: 1, limit: 2, id: $0) })
        #expect(sut.bundles.map(\.id) == ids)
    }

    @Test("Bundles by ID with repeated ID returns first bundle")
    func bundlesByIDWithRepeatedIDReturnsFirstBundle() {
        let first = makeBundle(.data, used: 1, limit: 2, id: "same")
        let second = makeBundle(.data, used: 9, limit: 10, id: "same")
        let sut = Environment().makeSut(bundles: [first, second])
        #expect(sut.bundlesByID["same"] == first)
        #expect(sut.bundlesByID.count == 1)
    }
}

private struct Environment {
    func makeSut(bundles: [MobileBundle]) -> MobileSubscription {
        makeSubscription(bundles: bundles)
    }
}
