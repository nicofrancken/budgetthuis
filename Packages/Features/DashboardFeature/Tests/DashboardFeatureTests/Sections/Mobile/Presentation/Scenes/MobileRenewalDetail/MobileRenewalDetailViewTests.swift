import Testing
@testable import DashboardFeature

@MainActor
struct MobileRenewalDetailViewTests {
    @Test func rendersTheRenewal() {
        let hosted = HostedView(Environment().makeSut(renewsAt: CalendarDay(year: 2027, month: 1, day: 20)))
        #expect(hosted.fittingSize.height > 0)
    }
}

@MainActor
private struct Environment {
    func makeSut(renewsAt: CalendarDay) -> MobileRenewalDetailView {
        MobileRenewalDetailView(renewsAt: renewsAt, onClose: {})
    }
}
