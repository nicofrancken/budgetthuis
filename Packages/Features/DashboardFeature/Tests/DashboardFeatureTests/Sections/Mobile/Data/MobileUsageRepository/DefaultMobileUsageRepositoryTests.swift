import Foundation
import Testing
@testable import DashboardFeature

@MainActor
struct DefaultMobileUsageRepositoryTests {
    @Test("Fetch mobile usage data returns data mapped to domain")
    func fetchMobileUsageDataReturnsDataMappedToDomain() async throws {
        let dto = makeUsageDTO(["a", "b"])
        let env = Environment(.success(dto))
        #expect(try await env.makeSut().fetchMobileUsageData() == mapped(dto))
    }

    @Test("Fetch mobile usage data with unrecognised bundles returns only recognised bundles")
    func fetchMobileUsageDataWithUnrecognisedBundlesReturnsOnlyRecognisedBundles() async throws {
        let dto = MobileUsageDataDTO(subscriptions: [
            makeSubscriptionDTO(bundles: [makeBundleDTO(id: "ok"), makeBundleDTO(id: "roaming", kind: "roaming")]),
        ])
        let env = Environment(.success(dto))
        let data = try await env.makeSut().fetchMobileUsageData()
        #expect(data.subscriptions[0].bundles.map(\.id) == ["ok"])
    }

    @Test("Fetch mobile usage data with unmappable subscriptions returns only mappable subscriptions")
    func fetchMobileUsageDataWithUnmappableSubscriptionsReturnsOnlyMappableSubscriptions() async throws {
        let dto = MobileUsageDataDTO(subscriptions: [
            makeSubscriptionDTO(id: "good"),
            makeSubscriptionDTO(id: "bad-date", renewsAt: "nope"),
            makeSubscriptionDTO(id: "bad-bundles", bundles: [makeBundleDTO(kind: "tv")]),
        ])
        let env = Environment(.success(dto))
        #expect(try await env.makeSut().fetchMobileUsageData().subscriptions.map(\.id) == ["good"])
    }

    @Test("Fetch mobile usage data with no subscriptions returns no subscriptions")
    func fetchMobileUsageDataWithNoSubscriptionsReturnsNoSubscriptions() async throws {
        let env = Environment(.success(MobileUsageDataDTO(subscriptions: [])))
        #expect(try await env.makeSut().fetchMobileUsageData().subscriptions.isEmpty)
    }

    @Test("Fetch mobile usage data for each data source error throws matching repository error", arguments: [
        (MobileUsageDataSourceError.offline, MobileUsageRepositoryError.offline),
        (.server, .server),
        (.decoding, .decoding),
    ])
    func fetchMobileUsageDataForEachDataSourceErrorThrowsMatchingRepositoryError(dataSourceError: MobileUsageDataSourceError, expected: MobileUsageRepositoryError) async {
        let env = Environment(.failure(dataSourceError))
        await #expect(throws: expected) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test("Fetch mobile usage data when cancelled throws cancellation error")
    func fetchMobileUsageDataWhenCancelledThrowsCancellationError() async {
        let env = Environment(.failure(CancellationError()))
        await #expect(throws: CancellationError.self) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test("Fetch mobile usage data after earlier fetch returns fresh data")
    func fetchMobileUsageDataAfterEarlierFetchReturnsFreshData() async throws {
        let env = Environment(.success(makeUsageDTO(["a"])), .success(makeUsageDTO(["b"])))
        let sut = env.makeSut()
        #expect(try await sut.fetchMobileUsageData().subscriptions.map(\.id) == ["a"])
        #expect(try await sut.fetchMobileUsageData().subscriptions.map(\.id) == ["b"])
    }

    @Test("Fetch mobile usage data does not call selection data source")
    func fetchMobileUsageDataDoesNotCallSelectionDataSource() async throws {
        let env = Environment(.success(makeUsageDTO(["a"])))
        _ = try await env.makeSut().fetchMobileUsageData()
        #expect(env.selectionDataSource.loadSelectedSubscriptionIDCallsCount == 0)
        #expect(env.selectionDataSource.saveSelectedSubscriptionIDCallsCount == 0)
    }

    @Test("Load selected subscription ID returns ID from selection data source")
    func loadSelectedSubscriptionIDReturnsIDFromSelectionDataSource() {
        let env = Environment(selectedID: "b", .success(makeUsageDTO()))
        #expect(env.makeSut().loadSelectedSubscriptionID() == "b")
        #expect(env.selectionDataSource.loadSelectedSubscriptionIDCallsCount == 1)
    }

    @Test("Save selected subscription ID passes every ID to selection data source")
    func saveSelectedSubscriptionIDPassesEveryIDToSelectionDataSource() {
        let env = Environment(.success(makeUsageDTO()))
        let sut = env.makeSut()
        sut.saveSelectedSubscriptionID("b")
        sut.saveSelectedSubscriptionID(nil)
        #expect(env.selectionDataSource.saveSelectedSubscriptionIDReceivedInvocations == ["b", nil])
    }
}

@MainActor
private struct Environment {
    let dataSource = MobileUsageDataSourceMock()
    let selectionDataSource = MobileSubscriptionSelectionDataSourceMock()

    /// - Parameters:
    ///   - selectedID: The Selected Subscription the selection data source remembers.
    ///   - results: One per fetch; the last one repeats.
    init(selectedID: String? = nil, _ results: Result<MobileUsageDataDTO, Error>...) {
        var results = results
        dataSource.fetchMobileUsageDataClosure = {
            try (results.count > 1 ? results.removeFirst() : results[0]).get()
        }
        selectionDataSource.loadSelectedSubscriptionIDClosure = { selectedID }
    }

    func makeSut() -> DefaultMobileUsageRepository {
        DefaultMobileUsageRepository(mobileUsageDataSource: dataSource, mobileSubscriptionSelectionDataSource: selectionDataSource)
    }
}
