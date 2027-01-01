import SwiftUI
import Swinject

/// Builds the screens of the Dashboard's coordinator. It gets the `Resolver` in its initialiser and resolves what a screen
/// needs from it, at the moment the coordinator asks for that screen, with the runtime values the compiler checks.
/// Views and view models never see the `Resolver`: they get what they need through their own initialisers.
@MainActor
final class DashboardCoordinatorResolver {
    private let resolver: any Resolver

    init(resolver: any Resolver) {
        self.resolver = resolver
    }

    func makeMobileUsageViewModel(output: @escaping (MobileUsageOutput) -> Void) -> MobileUsageViewModel {
        MobileUsageViewModel(repository: resolver.require((any MobileUsageRepository).self), output: output)
    }

    func makeMobileUsageView(viewModel: MobileUsageViewModel) -> MobileUsageView<MobileUsageViewModel> {
        MobileUsageView(viewModel: viewModel)
    }

    func makeMobileCallingBundleDetailView(detail: MobileBundle) -> MobileCallingBundleDetailView {
        MobileCallingBundleDetailView(detail: detail)
    }

    func makeMobileDataBundleDetailView(detail: MobileBundle) -> MobileDataBundleDetailView {
        MobileDataBundleDetailView(detail: detail)
    }

    func makeMobileRenewalDetailView(renewsAt: CalendarDay, onClose: @escaping () -> Void) -> MobileRenewalDetailView {
        MobileRenewalDetailView(renewsAt: renewsAt, onClose: onClose)
    }
}
