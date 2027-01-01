import SwiftUI
import Swinject

/// Builds the screens of the Dashboard's coordinator. It gets the `Resolver` in its initialiser and resolves what a screen
/// needs from it, at the moment the coordinator asks for that screen, with the runtime values the compiler checks.
/// Views and view models never see the `Resolver`: they get what they need through their own initialisers.
@MainActor
final class DashboardCoordinatorResolver: DashboardCoordinatorResolving {
    private let resolver: any Resolver

    init(resolver: any Resolver) {
        self.resolver = resolver
    }

    func resolveMobileUsageViewModel(output: @escaping (MobileUsageOutput) -> Void) -> MobileUsageViewModel {
        MobileUsageViewModel(repository: resolver.require((any MobileUsageRepository).self), output: output)
    }

    func resolveMobileUsageView(viewModel: MobileUsageViewModel) -> MobileUsageView<MobileUsageViewModel> {
        MobileUsageView(viewModel: viewModel)
    }

    func resolveMobileCallingBundleDetailView(detail: MobileBundle) -> MobileCallingBundleDetailView {
        MobileCallingBundleDetailView(detail: detail)
    }

    func resolveMobileDataBundleDetailView(detail: MobileBundle) -> MobileDataBundleDetailView {
        MobileDataBundleDetailView(detail: detail)
    }

    func resolveMobileRenewalDetailView(renewsAt: CalendarDay, onClose: @escaping () -> Void) -> MobileRenewalDetailView {
        MobileRenewalDetailView(renewsAt: renewsAt, onClose: onClose)
    }
}
