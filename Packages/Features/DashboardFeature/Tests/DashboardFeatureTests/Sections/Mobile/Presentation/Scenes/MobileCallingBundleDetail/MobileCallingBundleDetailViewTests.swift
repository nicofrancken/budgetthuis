import Testing
@testable import DashboardFeature

@MainActor
struct MobileCallingBundleDetailViewTests {
    @Test("Calling bundle detail view shows UIKit screen with total of bundle")
    func callingBundleDetailViewShowsUIKitScreenWithTotalOfBundle() async {
        let detail = makeBundle(.calling, used: 120, limit: nil, dailyUsage: [
            MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: 3), used: 45),
            MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: 4), used: 75),
        ])
        let hosted = HostedView(Environment().makeSut(detail))
        #expect(await waitUntil { hosted.contains(MobileCallingBundleDetailViewController.self) })
        #expect(hosted.labelTexts.contains { $0.contains("120") })
    }
}

@MainActor
private struct Environment {
    func makeSut(_ detail: MobileBundle) -> MobileCallingBundleDetailView {
        MobileCallingBundleDetailView(detail: detail)
    }
}
