import Foundation
import Swinject
import Navigation
import Testing
@testable import DashboardFeature

@MainActor
struct DashboardCoordinatorViewTests {
    // MARK: What the user did leads somewhere

    @Test("Mobile usage output with calling bundle selected pushes onto stack")
    func mobileUsageOutputWithCallingBundleSelectedPushesOntoStack() throws {
        let env = Environment()
        _ = env.makeSut()

        try env.send(.onBundleSelected(makeBundle(.calling, used: 500, limit: 7000)))

        #expect(env.navigator.path.count == 1)
        #expect(env.navigator.fullScreenCover == nil)
        #expect(env.navigator.presentedSheet == nil)
    }

    @Test("Mobile usage output with data bundle selected pushes onto stack")
    func mobileUsageOutputWithDataBundleSelectedPushesOntoStack() throws {
        let env = Environment()
        _ = env.makeSut()

        try env.send(.onBundleSelected(makeBundle(.data, used: 500, limit: 7000)))

        #expect(env.navigator.path.count == 1)
        #expect(env.navigator.fullScreenCover == nil)
        #expect(env.navigator.presentedSheet == nil)
    }

    @Test("Mobile usage output with renewal selected presents full screen cover")
    func mobileUsageOutputWithRenewalSelectedPresentsFullScreenCover() throws {
        let env = Environment()
        _ = env.makeSut()
        let day = CalendarDay(year: 2027, month: 2, day: 3)

        try env.send(.onRenewalSelected(renewsAt: day))

        #expect(env.navigator.fullScreenCover == .mobileRenewalDetail(renewsAt: day))
        #expect(env.navigator.path.isEmpty)
        #expect(env.navigator.presentedSheet == nil)
    }

    // MARK: What the coordinator asks its resolver for

    @Test("init resolves mobile usage view model once")
    func initResolvesMobileUsageViewModelOnce() {
        let env = Environment()
        _ = env.makeSut()
        #expect(env.resolver.resolveMobileUsageViewModelCallsCount == 1)
    }

    @Test("Destination with calling bundle route resolves calling bundle detail view for bundle")
    func destinationWithCallingBundleRouteResolvesCallingBundleDetailViewForBundle() {
        let env = Environment()
        let bundle = makeBundle(.calling, used: 500, limit: 7000)

        _ = env.makeSut().destination(for: .mobileBundleDetail(bundle))

        #expect(env.resolver.resolveMobileCallingBundleDetailViewReceivedInvocations == [bundle])
        #expect(env.resolver.resolveMobileDataBundleDetailViewCallsCount == 0)
    }

    @Test("Destination with data bundle route resolves data bundle detail view for bundle")
    func destinationWithDataBundleRouteResolvesDataBundleDetailViewForBundle() {
        let env = Environment()
        let bundle = makeBundle(.data, used: 500, limit: 7000)

        _ = env.makeSut().destination(for: .mobileBundleDetail(bundle))

        #expect(env.resolver.resolveMobileDataBundleDetailViewReceivedInvocations == [bundle])
        #expect(env.resolver.resolveMobileCallingBundleDetailViewCallsCount == 0)
    }

    @Test("Destination with renewal route resolves renewal detail view for renewal day")
    func destinationWithRenewalRouteResolvesRenewalDetailViewForRenewalDay() {
        let env = Environment()
        let day = CalendarDay(year: 2027, month: 2, day: 3)

        _ = env.makeSut().destination(for: .mobileRenewalDetail(renewsAt: day))

        #expect(env.resolver.resolveMobileRenewalDetailViewReceivedInvocations.map(\.renewsAt) == [day])
    }

    // MARK: The whole coordinator

    @Test("Dashboard when it appears sends mobile usage request")
    func dashboardWhenItAppearsSendsMobileUsageRequest() async throws {
        let env = Environment()
        let hosted = HostedView(DashboardCoordinatorView(resolver: env.container))

        #expect(await waitUntil { env.apiClient.requests.count == 1 })
        let request = try #require(env.apiClient.requests.first)
        #expect(request.url == URL(string: "https://example.invalid/mock/v1/mobile-usage"))
        #expect(await waitUntil { hosted.fittingSize.height > 0 })
    }
}

@MainActor
private struct Environment {
    typealias Response = ApiMobileUsageDataSource.MobileUsageEndpoint.Get.Response

    let apiClient = APIClientMock()
    let container: any Resolver
    /// Fakes the screens a route leads to, so a test sees which one the coordinator asked for.
    let resolver = DashboardCoordinatorResolvingMock()
    let navigator = Navigator<DashboardRoute>()

    init() {
        let subscriptions = makeUsageDTO(["a"]).subscriptions
        apiClient.sendDecodingResponseReturnValue = Response(customer: .init(subscriptions: subscriptions))
        container = makeAssembledContainer(apiClient: apiClient)

        resolver.resolveMobileUsageViewModelReturnValue = MobileUsageViewModel(repository: MobileUsageRepositoryMock(), output: { _ in })
        resolver.resolveMobileCallingBundleDetailViewClosure = { MobileCallingBundleDetailView(detail: $0) }
        resolver.resolveMobileDataBundleDetailViewClosure = { MobileDataBundleDetailView(detail: $0) }
        resolver.resolveMobileRenewalDetailViewClosure = { renewsAt, onClose in
            MobileRenewalDetailView(renewsAt: renewsAt, onClose: onClose)
        }
    }

    /// A coordinator that gets its screens from the fake resolver.
    func makeSut() -> DashboardCoordinatorView {
        DashboardCoordinatorView(coordinatorResolver: resolver, navigator: navigator)
    }

    /// What the mobile usage screen reports, through the `output` the coordinator gave its view model.
    func send(_ output: MobileUsageOutput) throws {
        let handler = try #require(resolver.resolveMobileUsageViewModelReceivedInvocations.first)
        handler(output)
    }
}
