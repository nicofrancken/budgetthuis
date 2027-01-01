import SwiftUI

/// What the Dashboard's coordinator needs to get its screens: it asks for a screen when it shows it, with the runtime
/// values the compiler checks. `DashboardCoordinatorResolver` is the implementation; a test passes a fake.
///
/// sourcery: AutoMockable
@MainActor
protocol DashboardCoordinatorResolving {
    func resolveMobileUsageViewModel(output: @escaping (MobileUsageOutput) -> Void) -> MobileUsageViewModel

    func resolveMobileUsageView(viewModel: MobileUsageViewModel) -> MobileUsageView<MobileUsageViewModel>

    func resolveMobileCallingBundleDetailView(detail: MobileBundle) -> MobileCallingBundleDetailView

    func resolveMobileDataBundleDetailView(detail: MobileBundle) -> MobileDataBundleDetailView

    func resolveMobileRenewalDetailView(renewsAt: CalendarDay, onClose: @escaping () -> Void) -> MobileRenewalDetailView
}
