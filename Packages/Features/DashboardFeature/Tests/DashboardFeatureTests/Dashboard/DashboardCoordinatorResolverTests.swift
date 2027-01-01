import Testing
@testable import DashboardFeature

@MainActor
struct DashboardCoordinatorResolverTests {
    @Test("Resolve mobile usage view model returns mobile usage view model")
    func resolveMobileUsageViewModelReturnsMobileUsageViewModel() {
        let viewModel = Environment().makeSut().resolveMobileUsageViewModel(output: { _ in })
        #expect(type(of: viewModel) == MobileUsageViewModel.self)
    }

    @Test("Resolve mobile usage view returns mobile usage view")
    func resolveMobileUsageViewReturnsMobileUsageView() {
        let sut = Environment().makeSut()
        let view = sut.resolveMobileUsageView(viewModel: sut.resolveMobileUsageViewModel(output: { _ in }))
        #expect(type(of: view) == MobileUsageView<MobileUsageViewModel>.self)
    }

    @Test("Resolve mobile calling bundle detail view returns mobile calling bundle detail view")
    func resolveMobileCallingBundleDetailViewReturnsMobileCallingBundleDetailView() {
        let view = Environment().makeSut().resolveMobileCallingBundleDetailView(detail: makeBundle(.calling, used: 120, limit: nil))
        #expect(type(of: view) == MobileCallingBundleDetailView.self)
    }

    @Test("Resolve mobile data bundle detail view returns mobile data bundle detail view")
    func resolveMobileDataBundleDetailViewReturnsMobileDataBundleDetailView() {
        let view = Environment().makeSut().resolveMobileDataBundleDetailView(detail: makeBundle(.data, used: 500, limit: 7000))
        #expect(type(of: view) == MobileDataBundleDetailView.self)
    }

    @Test("Resolve mobile renewal detail view returns mobile renewal detail view")
    func resolveMobileRenewalDetailViewReturnsMobileRenewalDetailView() {
        let view = Environment().makeSut().resolveMobileRenewalDetailView(
            renewsAt: CalendarDay(year: 2027, month: 1, day: 20),
            onClose: {}
        )
        #expect(type(of: view) == MobileRenewalDetailView.self)
    }
}

@MainActor
private struct Environment {
    /// On a container the way the app builds it, so resolving also checks what `MobileAssembly` registers.
    func makeSut() -> DashboardCoordinatorResolver {
        DashboardCoordinatorResolver(resolver: makeAssembledContainer())
    }
}
