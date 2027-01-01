import Foundation
import NetworkingInterfaces
import Testing
@testable import DashboardFeature

@MainActor
struct DashboardCoordinatorResolverTests {
    @Test("Make mobile usage view sends request to mobile usage endpoint of base URL")
    func makeMobileUsageViewSendsRequestToMobileUsageEndpointOfBaseURL() async throws {
        let env = Environment()
        let sut = env.makeSut()
        let hosted = HostedView(sut.makeMobileUsageView(viewModel: sut.makeMobileUsageViewModel(output: { _ in })))
        #expect(await waitUntil { env.apiClient.requests.count == 1 })
        let request = try #require(env.apiClient.requests.first)
        #expect(request.url == URL(string: "https://example.invalid/mock/v1/mobile-usage"))
        withExtendedLifetime(hosted) {}
    }

    @Test("Make mobile usage view saves selected subscription in storage")
    func makeMobileUsageViewSavesSelectedSubscriptionInStorage() async {
        let env = Environment()
        let sut = env.makeSut()
        let hosted = HostedView(sut.makeMobileUsageView(viewModel: sut.makeMobileUsageViewModel(output: { _ in })))
        #expect(await waitUntil { env.storage.setValueReceivedInvocations.map(\.key) == ["mobileUsage.selectedSubscriptionID"] })
        withExtendedLifetime(hosted) {}
    }

    @Test("Make mobile usage view model reports customer action to output")
    func makeMobileUsageViewModelReportsCustomerActionToOutput() async throws {
        let env = Environment()
        let recorder = OutputRecorder()
        let viewModel = env.makeSut().makeMobileUsageViewModel(output: recorder.record)

        await viewModel.perform(.load)
        await viewModel.perform(.selectRenewal)

        #expect(recorder.outputs.count == 1)
    }

    @Test("Make mobile calling bundle detail view returns UIKit screen")
    func makeMobileCallingBundleDetailViewReturnsUIKitScreen() async {
        let detail = MobileBundleDetailModel(totalText: "120 MIN", days: [])
        let hosted = HostedView(Environment().makeSut().makeMobileCallingBundleDetailView(detail: detail))
        #expect(await waitUntil { hosted.contains(MobileCallingBundleDetailViewController.self) })
    }

    @Test("Make mobile data bundle detail view returns SwiftUI screen")
    func makeMobileDataBundleDetailViewReturnsSwiftUIScreen() async {
        let detail = MobileBundleDetailModel(totalText: "500 MB", days: [])
        let hosted = HostedView(Environment().makeSut().makeMobileDataBundleDetailView(detail: detail))
        // Wait for the screen to render first, so that the absence of the UIKit screen is checked on a screen that is there.
        #expect(await waitUntil { hosted.fittingSize.height > 0 })
        #expect(!hosted.contains(MobileCallingBundleDetailViewController.self))
    }

    @Test("Make mobile bundle detail view with calling bundle returns UIKit screen")
    func makeMobileBundleDetailViewWithCallingBundleReturnsUIKitScreen() async {
        let bundle = makeBundle(.calling, used: 120, limit: nil)
        let hosted = HostedView(Environment().makeSut().makeMobileBundleDetailView(bundle: bundle))
        #expect(await waitUntil { hosted.contains(MobileCallingBundleDetailViewController.self) })
    }

    @Test("Make mobile bundle detail view with data bundle returns SwiftUI screen")
    func makeMobileBundleDetailViewWithDataBundleReturnsSwiftUIScreen() async {
        let bundle = makeBundle(.data, used: 500, limit: 7000)
        let hosted = HostedView(Environment().makeSut().makeMobileBundleDetailView(bundle: bundle))
        // Wait for the screen to render first, so that the absence of the UIKit screen is checked on a screen that is there.
        #expect(await waitUntil { hosted.fittingSize.height > 0 })
        #expect(!hosted.contains(MobileCallingBundleDetailViewController.self))
    }

    @Test("Make mobile renewal detail view renders screen")
    func makeMobileRenewalDetailViewRendersScreen() {
        let hosted = HostedView(
            Environment().makeSut().makeMobileRenewalDetailView(renewsAt: CalendarDay(year: 2027, month: 1, day: 20), onClose: {})
        )
        #expect(hosted.fittingSize.height > 0)
    }
}

@MainActor
private struct Environment {
    typealias Response = ApiMobileUsageDataSource.MobileUsageEndpoint.Get.Response

    let apiClient = APIClientMock()
    let storage = PersistentStorageMock()

    init() {
        let subscriptions = makeUsageDTO(["a"]).subscriptions
        apiClient.sendDecodingResponseReturnValue = Response(customer: .init(subscriptions: subscriptions))
    }

    /// On a container the way the app builds it, so these tests also cover what `MobileAssembly` wires together.
    func makeSut() -> DashboardCoordinatorResolver {
        DashboardCoordinatorResolver(resolver: makeAssembledContainer(apiClient: apiClient, storage: storage))
    }
}
