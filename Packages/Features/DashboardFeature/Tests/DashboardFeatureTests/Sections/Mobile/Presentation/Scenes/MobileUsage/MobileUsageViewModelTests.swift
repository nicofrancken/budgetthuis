import Foundation
import Testing
@testable import DashboardFeature

@MainActor
struct MobileUsageViewModelTests {
    @Test("init sets loading state")
    func initSetsLoadingState() {
        let env = Environment(.success(makeData()))
        #expect(env.makeSut().state == MobileUsageState(phase: .loading, error: nil))
    }

    @Test("init does not fetch mobile usage data")
    func initDoesNotFetchMobileUsageData() {
        let env = Environment(.success(makeData()))
        _ = env.makeSut()
        #expect(env.repository.fetchMobileUsageDataCallsCount == 0)
    }

    @Test("Perform load with saved selection selects saved subscription")
    func performLoadWithSavedSelectionSelectsSavedSubscription() async {
        let data = makeData(["a", "b"])
        let env = Environment(selectedID: "b", .success(data))
        let sut = env.makeSut()
        await sut.perform(.load)
        #expect(sut.state == MobileUsageState(phase: .loaded(overview(data, selecting: "b"))))
    }

    @Test("Perform load without saved selection selects and saves first subscription")
    func performLoadWithoutSavedSelectionSelectsAndSavesFirstSubscription() async {
        let data = makeData(["a", "b"])
        let env = Environment(.success(data))
        let sut = env.makeSut()
        await sut.perform(.load)
        #expect(sut.state == MobileUsageState(phase: .loaded(overview(data, selecting: "a"))))
        #expect(env.savedSelectionIDs.last == "a")
    }

    @Test("Perform load sets loaded state with screen text")
    func performLoadSetsLoadedStateWithScreenText() async throws {
        let env = Environment(.success(makeData(["a", "b"])))
        let sut = env.makeSut()
        await sut.perform(.load)

        let loaded = try #require(sut.state.overview)
        let selected = loaded.selected
        #expect(selected.id == "a")
        #expect(selected.phoneNumber == "06 - 12 34 56 78")
        #expect(selected.sections.map(\.bundleType) == [.data])
        #expect(!selected.renewalText.isEmpty)
        #expect(loaded.choices.map(\.id) == ["a", "b"])
    }

    @Test("Perform load when fetch fails sets empty state with error")
    func performLoadWhenFetchFailsSetsEmptyStateWithError() async {
        let env = Environment(.failure(MobileUsageRepositoryError.offline))
        let sut = env.makeSut()
        await sut.perform(.load)
        #expect(sut.state == MobileUsageState(phase: .empty, error: MobileUsageRepositoryError.offline.message))
    }

    @Test("Perform load after failed load clears error and sets loaded state")
    func performLoadAfterFailedLoadClearsErrorAndSetsLoadedState() async {
        let data = makeData()
        let env = Environment(.failure(MobileUsageRepositoryError.server), .success(data))
        let sut = env.makeSut()
        await sut.perform(.load)
        #expect(sut.state.error == MobileUsageRepositoryError.server.message)
        await sut.perform(.load)
        #expect(sut.state == MobileUsageState(phase: .loaded(overview(data))))
    }

    @Test("Perform refresh when fetch fails keeps loaded data and sets error")
    func performRefreshWhenFetchFailsKeepsLoadedDataAndSetsError() async {
        let data = makeData()
        let env = Environment(.success(data), .failure(MobileUsageRepositoryError.offline))
        let sut = env.makeSut()
        await sut.perform(.load)
        await sut.perform(.refresh)
        #expect(sut.state == MobileUsageState(phase: .loaded(overview(data)), error: MobileUsageRepositoryError.offline.message))
    }

    @Test("Perform refresh after failed refresh replaces data and clears error")
    func performRefreshAfterFailedRefreshReplacesDataAndClearsError() async {
        let old = makeData(["a"])
        let new = makeData(["a", "b"])
        let env = Environment(.success(old), .failure(MobileUsageRepositoryError.offline), .success(new))
        let sut = env.makeSut()
        await sut.perform(.load)
        await sut.perform(.refresh)
        #expect(sut.state.error == MobileUsageRepositoryError.offline.message)
        await sut.perform(.refresh)
        #expect(sut.state == MobileUsageState(phase: .loaded(overview(new, selecting: "a"))))
    }

    @Test("Perform load with no subscriptions sets empty state without error")
    func performLoadWithNoSubscriptionsSetsEmptyStateWithoutError() async {
        let env = Environment(selectedID: "a", .success(MobileUsageData(subscriptions: [])))
        let sut = env.makeSut()
        await sut.perform(.load)
        #expect(sut.state == MobileUsageState(phase: .empty, error: nil))
        #expect(sut.state.overview == nil)
    }

    @Test("Perform refresh when state is empty sets loaded state")
    func performRefreshWhenStateIsEmptySetsLoadedState() async {
        let data = makeData()
        let env = Environment(.success(MobileUsageData(subscriptions: [])), .success(data))
        let sut = env.makeSut()
        await sut.perform(.load)
        #expect(sut.state.phase == .empty)
        await sut.perform(.refresh)
        #expect(sut.state.phase == .loaded(overview(data)))
    }

    @Test("Perform select subscription saves selection and keeps it after refresh")
    func performSelectSubscriptionSavesSelectionAndKeepsItAfterRefresh() async {
        let env = Environment(.success(makeData(["a", "b"])))
        let sut = env.makeSut()
        await sut.perform(.load)
        await sut.perform(.selectSubscription("b"))
        #expect(sut.state.overview?.selected.id == "b")
        #expect(env.savedSelectionIDs.last == "b")
        await sut.perform(.refresh)
        #expect(sut.state.overview?.selected.id == "b")
    }

    @Test("Perform select subscription replaces overview with that subscription")
    func performSelectSubscriptionReplacesOverviewWithThatSubscription() async {
        let data = makeData(["a", "b", "c"])
        let env = Environment(.success(data))
        let sut = env.makeSut()
        await sut.perform(.load)
        await sut.perform(.selectSubscription("c"))
        #expect(sut.state == MobileUsageState(phase: .loaded(overview(data, selecting: "c"))))
        #expect(sut.state.overview?.choices.map(\.id) == ["a", "b", "c"])
    }

    @Test("Perform load when saved subscription is missing selects first subscription")
    func performLoadWhenSavedSubscriptionIsMissingSelectsFirstSubscription() async {
        let env = Environment(selectedID: "gone", .success(makeData(["a", "b"])))
        let sut = env.makeSut()
        await sut.perform(.load)
        #expect(sut.state.overview?.selected.id == "a")
        #expect(env.savedSelectionIDs.last == "a")
    }

    @Test("Perform select bundle outputs selected bundle")
    func performSelectBundleOutputsSelectedBundle() async {
        let data = makeBundle(.data, used: 500, limit: 7000, id: "data-1")
        let calling = makeBundle(.calling, used: 45, limit: nil, id: "calling-1")
        let env = Environment(.success(makeUsageData(bundles: [data, calling])))
        let sut = env.makeSut()
        await sut.perform(.load)
        await sut.perform(.selectBundle("calling-1"))
        await sut.perform(.selectBundle("data-1"))
        #expect(env.output.outputs == [.onBundleSelected(calling), .onBundleSelected(data)])
    }

    @Test("Perform select renewal outputs renewal day of selected subscription")
    func performSelectRenewalOutputsRenewalDayOfSelectedSubscription() async {
        let first = makeSubscription(id: "a", renewsAt: CalendarDay(year: 2027, month: 1, day: 20))
        let second = makeSubscription(id: "b", renewsAt: CalendarDay(year: 2027, month: 2, day: 3))
        let env = Environment(selectedID: "b", .success(MobileUsageData(subscriptions: [first, second])))
        let sut = env.makeSut()
        await sut.perform(.load)
        await sut.perform(.selectRenewal)
        #expect(env.output.outputs == [.onRenewalSelected(renewsAt: CalendarDay(year: 2027, month: 2, day: 3))])
    }

    @Test("Perform select bundle with bundle of other subscription outputs nothing")
    func performSelectBundleWithBundleOfOtherSubscriptionOutputsNothing() async {
        let other = makeBundle(.data, used: 1, limit: 2, id: "other-bundle")
        let first = makeSubscription(id: "a", bundles: [makeBundle(.data, used: 1, limit: 2, id: "a-bundle")])
        let second = makeSubscription(id: "b", bundles: [other])
        let env = Environment(.success(MobileUsageData(subscriptions: [first, second])))
        let sut = env.makeSut()
        await sut.perform(.load) // "a" is selected
        await sut.perform(.selectBundle("other-bundle"))
        #expect(env.output.outputs.isEmpty)
    }

    @Test("Perform select bundle and renewal before load output nothing")
    func performSelectBundleAndRenewalBeforeLoadOutputNothing() async {
        let env = Environment(.success(makeData()))
        let sut = env.makeSut()
        await sut.perform(.selectBundle("anything"))
        await sut.perform(.selectRenewal)
        #expect(env.output.outputs.isEmpty)
    }

    @Test("Perform load refresh and select subscription output nothing")
    func performLoadRefreshAndSelectSubscriptionOutputNothing() async {
        let env = Environment(.success(makeData()))
        let sut = env.makeSut()
        await sut.perform(.load)
        await sut.perform(.refresh)
        await sut.perform(.selectSubscription("sub-1"))
        #expect(env.output.outputs.isEmpty)
    }

    @Test("Perform select subscription with unknown subscription keeps selection")
    func performSelectSubscriptionWithUnknownSubscriptionKeepsSelection() async {
        let env = Environment(.success(makeData(["a"])))
        let sut = env.makeSut()
        await sut.perform(.load)
        await sut.perform(.selectSubscription("nope"))
        #expect(sut.state.overview?.selected.id == "a")
        #expect(env.savedSelectionIDs.last == "a")
    }

    /// A new request cancels the one in flight, so the screen shows the answer to the user's latest action.
    @MainActor
    @Suite("Overlapping requests")
    struct OverlappingRequests {
        @Test("Perform load when refresh supersedes it does not apply its answer")
        func performLoadWhenRefreshSupersedesItDoesNotApplyItsAnswer() async {
            let env = Environment()
            var pending: [CheckedContinuation<MobileUsageData, Error>] = []
            env.repository.fetchMobileUsageDataClosure = { try await withCheckedThrowingContinuation { pending.append($0) } }
            let sut = env.makeSut()

            let load = Task { await sut.perform(.load) }
            while pending.count < 1 { await Task.yield() }
            let refresh = Task { await sut.perform(.refresh) }
            while pending.count < 2 { await Task.yield() }

            let new = makeData(["new"])
            pending[1].resume(returning: new)
            await refresh.value
            pending[0].resume(returning: makeData(["old"]))
            await load.value

            #expect(sut.state.overview?.selected.id == "new")
            #expect(sut.state.phase == .loaded(overview(new)))
        }

        @Test("Perform refresh while load is in flight cancels load")
        func performRefreshWhileLoadIsInFlightCancelsLoad() async {
            let env = Environment()
            var pending: [CheckedContinuation<MobileUsageData, Error>] = []
            var cancelledWhenAnswered: [Bool] = []
            env.repository.fetchMobileUsageDataClosure = {
                let data = try await withCheckedThrowingContinuation { pending.append($0) }
                cancelledWhenAnswered.append(Task.isCancelled)
                return data
            }
            let sut = env.makeSut()

            let load = Task { await sut.perform(.load) }
            while pending.count < 1 { await Task.yield() }
            let refresh = Task { await sut.perform(.refresh) }
            while pending.count < 2 { await Task.yield() }

            pending[1].resume(returning: makeData(["new"]))
            await refresh.value
            pending[0].resume(returning: makeData(["old"]))
            await load.value

            // The refresh answered first and was not cancelled; the older load was cancelled when the refresh started.
            #expect(cancelledWhenAnswered == [false, true])
        }

        @Test("Perform load when caller is cancelled cancels fetch and keeps loading state")
        func performLoadWhenCallerIsCancelledCancelsFetchAndKeepsLoadingState() async {
            let env = Environment()
            var pending: [CheckedContinuation<MobileUsageData, Error>] = []
            var cancelledWhenAnswered: [Bool] = []
            env.repository.fetchMobileUsageDataClosure = {
                let data = try await withCheckedThrowingContinuation { pending.append($0) }
                cancelledWhenAnswered.append(Task.isCancelled)
                return data
            }
            let sut = env.makeSut()

            // The view cancels the task of `.task` when the screen goes away.
            let load = Task { await sut.perform(.load) }
            while pending.count < 1 { await Task.yield() }
            load.cancel()
            pending[0].resume(returning: makeData(["a"]))
            await load.value

            #expect(cancelledWhenAnswered == [true])
            #expect(sut.state.phase == .loading)
        }
    }
}

/// What the view model turns the data into, with this Subscription selected (the first one by default).
private func overview(_ data: MobileUsageData, selecting id: MobileSubscription.ID? = nil) -> MobileUsageOverviewModel {
    let selected = data.subscriptions.first { $0.id == id } ?? data.subscriptions[0]
    return MobileUsageModelMapper().map(data, selected: selected)
}

private extension MobileUsageState {
    /// The overview, when the state is loaded.
    var overview: MobileUsageOverviewModel? {
        if case .loaded(let overview) = phase { overview } else { nil }
    }
}

@MainActor
private struct Environment {
    let repository = MobileUsageRepositoryMock()
    let output = OutputRecorder()

    /// - Parameters:
    ///   - selectedID: The Selected Subscription the repository remembers from an earlier launch.
    ///   - results: One per fetch; the last one repeats.
    init(selectedID: MobileSubscription.ID? = nil, _ results: Result<MobileUsageData, Error>...) {
        var results = results
        repository.fetchMobileUsageDataClosure = {
            try (results.count > 1 ? results.removeFirst() : results[0]).get()
        }
        repository.loadSelectedSubscriptionIDClosure = { selectedID }
    }

    /// What the view model asked the repository to remember, in order.
    var savedSelectionIDs: [MobileSubscription.ID?] { repository.saveSelectedSubscriptionIDReceivedInvocations }

    func makeSut() -> MobileUsageViewModel {
        MobileUsageViewModel(repository: repository, output: output.record)
    }
}
