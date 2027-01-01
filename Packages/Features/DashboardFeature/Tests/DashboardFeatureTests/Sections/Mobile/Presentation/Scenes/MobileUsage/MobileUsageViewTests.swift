import Testing
@testable import DashboardFeature

@MainActor
struct MobileUsageViewTests {
    @Test("Mobile usage when screen appears loads usage once and shows content")
    func mobileUsageWhenScreenAppearsLoadsUsageOnceAndShowsContent() async {
        let env = Environment()
        let hosted = HostedView(env.makeSut())
        #expect(await waitUntil { env.viewModel.state.phase != .loading })
        #expect(env.repository.fetchMobileUsageDataCallsCount == 1)
        #expect(hosted.fittingSize.height > 0)
    }

    @Test("Mobile usage after load shows loaded usage")
    func mobileUsageAfterLoadShowsLoadedUsage() async {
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
