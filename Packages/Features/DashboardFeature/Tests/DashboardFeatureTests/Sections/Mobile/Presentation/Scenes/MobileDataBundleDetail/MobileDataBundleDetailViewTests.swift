import Testing
@testable import DashboardFeature

@MainActor
struct MobileDataBundleDetailViewTests {
    @Test("Data bundle detail with daily usage renders content")
    func dataBundleDetailWithDailyUsageRendersContent() {
        let hosted = HostedView(Environment().makeSut(MobileBundleDetailModel(totalText: "500 MB", days: [day("2027-01-03", "500 MB")])))
        #expect(hosted.fittingSize.height > 0)
    }

    @Test("Data bundle detail without daily usage renders content")
    func dataBundleDetailWithoutDailyUsageRendersContent() {
        let hosted = HostedView(Environment().makeSut(MobileBundleDetailModel(totalText: "500 MB", days: [])))
        #expect(hosted.fittingSize.height > 0)
    }

    private func day(_ id: String, _ valueText: String) -> MobileBundleDetailModel.Day {
        MobileBundleDetailModel.Day(id: id, dateText: "ma 3 jan", valueText: valueText, accessibilityText: "maandag 3 januari, \(valueText)")
    }
}

@MainActor
private struct Environment {
    func makeSut(_ detail: MobileBundleDetailModel) -> MobileDataBundleDetailView {
        MobileDataBundleDetailView(detail: detail)
    }
}
