import Foundation
import Observation

@MainActor
@Observable
final class MobileUsageViewModel: MobileUsageViewModeling {
    @ObservationIgnored private let repository: any MobileUsageRepository
    @ObservationIgnored private let mapper = MobileUsageModelMapper()
    @ObservationIgnored private let output: (MobileUsageOutput) -> Void
    
    /// What the last successful load returned. The cards are built from it, so it is where a picked card's Bundle comes from.
    @ObservationIgnored private var mobileUsageData: MobileUsageData?
    
    /// The fetch in flight. A new fetch cancels it, so the screen shows the answer to the user's latest action and never goes
    /// back to older data, and an answer that is no longer wanted is not downloaded at all.
    @ObservationIgnored private var fetchTask: Task<Void, Never>?
    @ObservationIgnored private var fetchID = UUID()
    
    private(set) var state: MobileUsageState

    init(
        repository: any MobileUsageRepository,
        output: @escaping (MobileUsageOutput) -> Void
    ) {
        self.repository = repository
        self.output = output
        state = MobileUsageState(phase: .loading)
    }

    func perform(_ action: MobileUsageAction) async {
        switch action {
        case .load:
            state.error = nil
            if case .empty = state.phase { state.phase = .loading }
            await fetchMobileUsageData()
        case .refresh:
            // The phase stays as it is: the system refresh spinner covers the wait.
            state.error = nil
            await fetchMobileUsageData()
        case .selectSubscription(let id):
            select(id)
        case let .selectBundle(id):
            guard let bundle = selectedSubscriptionData?.bundlesByID[id] else { return }
            output(.onBundleSelected(bundle))
        case .selectRenewal:
            guard let subscription = selectedSubscriptionData else { return }
            output(.onRenewalSelected(renewsAt: subscription.renewsAt))
        }
    }

    /// Starts a fetch, cancels the one still in flight and waits for the new one. When the caller is cancelled, for example
    /// when the screen goes away, the fetch is cancelled with it.
    private func fetchMobileUsageData() async {
        fetchTask?.cancel()

        let id = UUID()
        fetchID = id

        let task = Task {
            await fetchMobileUsageData(id: id)
        }

        fetchTask = task

        await withTaskCancellationHandler {
            await task.value
        } onCancel: {
            task.cancel()
        }

        if fetchID == id {
            fetchTask = nil
        }
    }

    private func fetchMobileUsageData(id: UUID) async {
        do {
            let data = try await repository.fetchMobileUsageData()

            try Task.checkCancellation()

            guard fetchID == id else { return }

            updateState(data)
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled, fetchID == id else { return }

            if case .loading = state.phase {
                state.phase = .empty
            }

            state.error = ((error as? MobileUsageRepositoryError) ?? .server).message
        }
    }

    /// The Selected Subscription: the one the state's overview shows.
    private var selectedSubscriptionID: MobileSubscription.ID? {
        guard case .loaded(let overview) = state.phase else { return nil }
        return overview.selected.id
    }

    /// The domain data of the Selected Subscription, where a picked card's Bundle comes from.
    private var selectedSubscriptionData: MobileSubscription? {
        mobileUsageData?.subscriptions.first { $0.id == selectedSubscriptionID }
    }

    private func updateState(_ data: MobileUsageData) {
        self.mobileUsageData = data

        state.error = nil

        let storedSubscriptionID = selectedSubscriptionID ?? repository.loadSelectedSubscriptionID()

        guard let selection = resolveSelection(stored: storedSubscriptionID, in: data) else {
            state.phase = .empty
            return
        }

        repository.saveSelectedSubscriptionID(selection.id)

        state.phase = .loaded(mapper.map(data, selected: selection))
    }

    private func select(_ id: MobileSubscription.ID) {
        guard case .loaded = state.phase,
              let data = mobileUsageData,
              let subscription = data.subscriptions.first(where: { $0.id == id }) else {
            return
        }

        repository.saveSelectedSubscriptionID(id)

        state.phase = .loaded(mapper.map(data, selected: subscription))
    }

    /// The stored selection if it still exists, otherwise the first Subscription.
    private func resolveSelection(stored: MobileSubscription.ID?, in data: MobileUsageData) -> MobileSubscription? {
        data.subscriptions.first { $0.id == stored } ?? data.subscriptions.first
    }
}
