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

    /// The view model of the mobile usage overview. It has to outlive the overview (the Dashboard switches between its
    /// Sections), so the caller holds on to it.
    /// - Parameter output: Called with what the user did. The caller decides where that leads.
    func makeMobileUsageViewModel(output: @escaping (MobileUsageOutput) -> Void) -> MobileUsageViewModel {
        MobileUsageViewModel(repository: resolver.require((any MobileUsageRepository).self), output: output)
    }

    func makeMobileUsageView(viewModel: MobileUsageViewModel) -> MobileUsageView<MobileUsageViewModel> {
        MobileUsageView(viewModel: viewModel)
    }

    /// The detail of a Bundle: the screen follows the Bundle's type. The text is made here, when the screen opens, so the
    /// screens only lay out what they are given.
    @ViewBuilder
    func makeMobileBundleDetailView(bundle: MobileBundle) -> some View {
        let detail = MobileBundleDetailModelMapper().map(bundle)
        switch bundle.bundleType {
        case .calling: makeMobileCallingBundleDetailView(detail: detail)
        case .data: makeMobileDataBundleDetailView(detail: detail)
        }
    }

    func makeMobileCallingBundleDetailView(detail: MobileBundleDetailModel) -> MobileCallingBundleDetailView {
        MobileCallingBundleDetailView(detail: detail)
    }

    func makeMobileDataBundleDetailView(detail: MobileBundleDetailModel) -> MobileDataBundleDetailView {
        MobileDataBundleDetailView(detail: detail)
    }

    func makeMobileRenewalDetailView(renewsAt: CalendarDay, onClose: @escaping () -> Void) -> MobileRenewalDetailView {
        MobileRenewalDetailView(renewsAt: renewsAt, onClose: onClose)
    }
}
