import Testing
@testable import DashboardFeature

@MainActor
struct MobileUsageViewTests {
    @Test func loadsTheUsageWhenItAppears() async {
        let env = Environment()
        let hosted = HostedView(env.makeSut())
        #expect(await waitUntil { env.viewModel.state.phase != .loading })
        #expect(env.repository.fetchMobileUsageDataCallsCount == 1)
        #expect(hosted.fittingSize.height > 0)
    }

    @Test func showsTheLoadedUsage() async {
        let env = Environment()
        let hosted = HostedView(env.makeSut())
        let loaded = await waitUntil { env.viewModel.state.phase != .loading }
        #expect(loaded)
        #expect(hosted.fittingSize.height > 100)
    }
}

@MainActor
private struct Environment {
    let repository = MobileUsageRepositoryMock()
    let viewModel: MobileUsageViewModel

    init() {
        repository.fetchMobileUsageDataClosure = { makeData(["a", "b"]) }
        repository.loadSelectedSubscriptionIDClosure = { nil }
        viewModel = MobileUsageViewModel(repository: repository, output: { _ in })
    }

    func makeSut() -> MobileUsageView<MobileUsageViewModel> {
        MobileUsageView(viewModel: viewModel)
    }
}
