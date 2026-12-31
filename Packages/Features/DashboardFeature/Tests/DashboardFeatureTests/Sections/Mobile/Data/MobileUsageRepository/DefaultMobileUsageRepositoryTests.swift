import Foundation
import Testing
@testable import DashboardFeature

@MainActor
struct DefaultMobileUsageRepositoryTests {
    @Test func fetchReturnsTheDataSourcesDataMappedToTheDomain() async throws {
        let dto = makeUsageDTO(["a", "b"])
        let env = Environment(.success(dto))
        #expect(try await env.makeSut().fetchMobileUsageData() == mapped(dto))
    }

    @Test func unrecognisedBundlesNeverReachTheDomain() async throws {
        let dto = MobileUsageDataDTO(subscriptions: [
            makeSubscriptionDTO(bundles: [makeBundleDTO(id: "ok"), makeBundleDTO(id: "roaming", kind: "roaming")]),
        ])
        let env = Environment(.success(dto))
        let data = try await env.makeSut().fetchMobileUsageData()
        #expect(data.subscriptions[0].bundles.map(\.id) == ["ok"])
    }

    @Test func subscriptionsThatCannotBeMappedAreDropped() async throws {
        let dto = MobileUsageDataDTO(subscriptions: [
            makeSubscriptionDTO(id: "good"),
            makeSubscriptionDTO(id: "bad-date", renewsAt: "nope"),
            makeSubscriptionDTO(id: "bad-bundles", bundles: [makeBundleDTO(kind: "tv")]),
        ])
        let env = Environment(.success(dto))
        #expect(try await env.makeSut().fetchMobileUsageData().subscriptions.map(\.id) == ["good"])
    }

    @Test func noSubscriptionsIsAValidAnswer() async throws {
        let env = Environment(.success(MobileUsageDataDTO(subscriptions: [])))
        #expect(try await env.makeSut().fetchMobileUsageData().subscriptions.isEmpty)
    }

    @Test(arguments: [
        (MobileUsageDataSourceError.offline, MobileUsageRepositoryError.offline),
        (.server, .server),
        (.decoding, .decoding),
    ])
    func aFailedFetchThrowsTheMatchingRepositoryError(dataSourceError: MobileUsageDataSourceError, expected: MobileUsageRepositoryError) async {
        let env = Environment(.failure(dataSourceError))
        await #expect(throws: expected) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test func aCancelledFetchStaysACancellation() async {
        let env = Environment(.failure(CancellationError()))
        await #expect(throws: CancellationError.self) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test func everyFetchAsksTheDataSourceAgain() async throws {
        let env = Environment(.success(makeUsageDTO(["a"])), .success(makeUsageDTO(["b"])))
        let sut = env.makeSut()
        #expect(try await sut.fetchMobileUsageData().subscriptions.map(\.id) == ["a"])
        #expect(try await sut.fetchMobileUsageData().subscriptions.map(\.id) == ["b"])
    }

    @Test func fetchingDoesNotTouchTheSelection() async throws {
        let env = Environment(.success(makeUsageDTO(["a"])))
        _ = try await env.makeSut().fetchMobileUsageData()
        #expect(env.selectionDataSource.loadSelectedSubscriptionIDCallsCount == 0)
        #expect(env.selectionDataSource.saveSelectedSubscriptionIDCallsCount == 0)
    }

    @Test func theRememberedSelectionComesFromTheSelectionDataSource() {
        let env = Environment(selectedID: "b", .success(makeUsageDTO()))
        #expect(env.makeSut().loadSelectedSubscriptionID() == "b")
        #expect(env.selectionDataSource.loadSelectedSubscriptionIDCallsCount == 1)
    }

    @Test func savingTheSelectionHandsItToTheSelectionDataSource() {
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
