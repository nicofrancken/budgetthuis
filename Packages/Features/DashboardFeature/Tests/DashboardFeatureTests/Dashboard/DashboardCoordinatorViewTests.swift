import Foundation
import Swinject
import Navigation
import Testing
@testable import DashboardFeature

@MainActor
struct DashboardCoordinatorViewTests {
    // MARK: What the user did leads somewhere

    @Test("Handle mobile usage output navigation with calling bundle selected pushes onto stack")
    func handleMobileUsageOutputNavigationWithCallingBundleSelectedPushesOntoStack() {
        let navigator = Navigator<DashboardRoute>()

        DashboardCoordinatorView.handleMobileUsageOutputNavigation(
            .onBundleSelected(makeBundle(.calling, used: 500, limit: 7000)),
            using: navigator
        )

        #expect(navigator.path.count == 1)
        #expect(navigator.fullScreenCover == nil)
        #expect(navigator.presentedSheet == nil)
    }
    
    @Test("Handle mobile usage output navigation with data bundle selected pushes onto stack")
    func handleMobileUsageOutputNavigationWithDataBundleSelectedPushesOntoStack() {
        let navigator = Navigator<DashboardRoute>()

        DashboardCoordinatorView.handleMobileUsageOutputNavigation(
            .onBundleSelected(makeBundle(.data, used: 500, limit: 7000)),
            using: navigator
        )

        #expect(navigator.path.count == 1)
        #expect(navigator.fullScreenCover == nil)
        #expect(navigator.presentedSheet == nil)
    }

    @Test("Handle mobile usage output navigation with renewal selected presents full screen cover")
    func handleMobileUsageOutputNavigationWithRenewalSelectedPresentsFullScreenCover() {
        let navigator = Navigator<DashboardRoute>()
        let day = CalendarDay(year: 2027, month: 2, day: 3)

        DashboardCoordinatorView.handleMobileUsageOutputNavigation(.onRenewalSelected(renewsAt: day), using: navigator)

        #expect(navigator.fullScreenCover == .mobileRenewalDetail(renewsAt: day))
        #expect(navigator.path.isEmpty)
        #expect(navigator.presentedSheet == nil)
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

    init() {
        let subscriptions = makeUsageDTO(["a"]).subscriptions
        apiClient.sendDecodingResponseReturnValue = Response(customer: .init(subscriptions: subscriptions))
        container = makeAssembledContainer(apiClient: apiClient)
    }
}
