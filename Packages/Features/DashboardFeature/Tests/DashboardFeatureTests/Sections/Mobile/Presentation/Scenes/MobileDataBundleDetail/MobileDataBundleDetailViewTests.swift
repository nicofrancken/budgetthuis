import Testing
@testable import DashboardFeature

@MainActor
struct MobileDataBundleDetailViewTests {
    @Test("Data bundle detail with daily usage renders content")
    func dataBundleDetailWithDailyUsageRendersContent() {
        let hosted = HostedView(Environment().makeSut(makeBundle(.data, used: 500, limit: 7000, dailyUsage: [MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: 3), used: 500)])))
        #expect(hosted.fittingSize.height > 0)
    }

    @Test("Data bundle detail without daily usage renders content")
    func dataBundleDetailWithoutDailyUsageRendersContent() {
        let hosted = HostedView(Environment().makeSut(makeBundle(.data, used: 500, limit: 7000)))
        #expect(hosted.fittingSize.height > 0)
    }
}

@MainActor
private struct Environment {
    func makeSut(_ detail: MobileBundle) -> MobileDataBundleDetailView {
        MobileDataBundleDetailView(detail: detail)
    }
}
