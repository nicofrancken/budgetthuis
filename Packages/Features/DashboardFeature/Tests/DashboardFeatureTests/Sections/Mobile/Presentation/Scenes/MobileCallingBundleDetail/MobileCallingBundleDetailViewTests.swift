import Testing
@testable import DashboardFeature

@MainActor
struct MobileCallingBundleDetailViewTests {
    @Test("Calling bundle detail view shows UIKit screen with total of bundle")
    func callingBundleDetailViewShowsUIKitScreenWithTotalOfBundle() async {
        let detail = MobileBundleDetailModel(totalText: "120 MIN", days: [
            MobileBundleDetailModel.Day(id: "2027-01-04", dateText: "ma 4 jan", valueText: "75 MIN", accessibilityText: "maandag 4 januari, 75 MIN"),
            MobileBundleDetailModel.Day(id: "2027-01-03", dateText: "zo 3 jan", valueText: "45 MIN", accessibilityText: "zondag 3 januari, 45 MIN"),
        ])
        let hosted = HostedView(Environment().makeSut(detail))
        #expect(await waitUntil { hosted.contains(MobileCallingBundleDetailViewController.self) })
        #expect(hosted.labelTexts.contains { $0.contains("120") })
    }
}

@MainActor
private struct Environment {
    func makeSut(_ detail: MobileBundleDetailModel) -> MobileCallingBundleDetailView {
        MobileCallingBundleDetailView(detail: detail)
    }
}
