import Navigation
import Swinject
import SwiftUI

public struct DashboardCoordinatorView: View {
    private let coordinatorResolver: DashboardCoordinatorResolver
    @State private var navigator: Navigator<DashboardRoute>
    /// Held, not rebuilt in `body`: SwiftUI can evaluate `body` again, and a new view model would load from scratch.
    @State private var mobileUsageViewModel: MobileUsageViewModel

    /// - Parameter resolver: Resolves the Dashboard's registrations (see `DashboardAssembly`).
    public init(resolver: any Resolver) {
        let navigator = Navigator<DashboardRoute>()
        coordinatorResolver = DashboardCoordinatorResolver(resolver: resolver)
        _navigator = State(initialValue: navigator)
        _mobileUsageViewModel = State(
            initialValue: coordinatorResolver.makeMobileUsageViewModel { output in
                Self.handleMobileUsageOutputNavigation(output, using: navigator)
            }
        )
    }

    public var body: some View {
        NavigatorCoordinatorView(
            navigator: navigator,
            root: {
                DashboardView { section in
                    switch section {
                    case .mobile:
                        coordinatorResolver.makeMobileUsageView(viewModel: mobileUsageViewModel)
                    case .energy, .internetAndTV:
                        PlaceholderView()
                    }
                }
            },
            destinationView: destination(for:)
        )
    }

    @ViewBuilder
    private func destination(for route: DashboardRoute) -> some View {
        switch route {
        case .mobileBundleDetail(let bundle):
            switch bundle.bundleType {
            case .calling:
                coordinatorResolver.makeMobileCallingBundleDetailView(detail: bundle)
            case .data:
                coordinatorResolver.makeMobileDataBundleDetailView(detail: bundle)
            }
            
        case .mobileRenewalDetail(let renewsAt):
            coordinatorResolver.makeMobileRenewalDetailView(
                renewsAt: renewsAt,
                onClose: { navigator.dismiss() }
            )
        }
    }
    
    /// Where what the user did on the mobile usage screen leads: a Bundle pushes its detail, the renewal opens over the
    /// whole Dashboard.
    static func handleMobileUsageOutputNavigation(
        _ output: MobileUsageOutput,
        using navigator: Navigator<DashboardRoute>
    ) {
        switch output {
        case let .onBundleSelected(bundle):
            navigator.navigate(to: .mobileBundleDetail(bundle))
        case let .onRenewalSelected(renewsAt):
            navigator.navigate(
                to: .mobileRenewalDetail(renewsAt: renewsAt),
                navigationStyle: .presentFullScreenCover
            )
        }
    }
}
