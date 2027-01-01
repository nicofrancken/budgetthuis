import Navigation
import Swinject
import SwiftUI

public struct DashboardCoordinatorView: View {
    private let coordinatorResolver: any DashboardCoordinatorResolving
    @State private var navigator: Navigator<DashboardRoute>
    /// Held, not rebuilt in `body`: SwiftUI can evaluate `body` again, and a new view model would load from scratch.
    @State private var mobileUsageViewModel: MobileUsageViewModel

    /// - Parameter resolver: Resolves the Dashboard's registrations (see `DashboardAssembly`).
    public init(resolver: any Resolver) {
        self.init(coordinatorResolver: DashboardCoordinatorResolver(resolver: resolver))
    }

    /// - Parameters:
    ///   - coordinatorResolver: Gets the screens the coordinator shows.
    ///   - navigator: What the coordinator navigates with; a test passes its own to see where the navigation leads.
    init(coordinatorResolver: any DashboardCoordinatorResolving, navigator: Navigator<DashboardRoute> = Navigator()) {
        self.coordinatorResolver = coordinatorResolver
        _navigator = State(initialValue: navigator)
        _mobileUsageViewModel = State(
            initialValue: coordinatorResolver.resolveMobileUsageViewModel { output in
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
                        coordinatorResolver.resolveMobileUsageView(viewModel: mobileUsageViewModel)
                    case .energy, .internetAndTV:
                        PlaceholderView()
                    }
                }
            },
            destinationView: destination(for:)
        )
    }

    @ViewBuilder
    func destination(for route: DashboardRoute) -> some View {
        switch route {
        case .mobileBundleDetail(let bundle):
            switch bundle.bundleType {
            case .calling:
                coordinatorResolver.resolveMobileCallingBundleDetailView(detail: bundle)
            case .data:
                coordinatorResolver.resolveMobileDataBundleDetailView(detail: bundle)
            }
            
        case .mobileRenewalDetail(let renewsAt):
            coordinatorResolver.resolveMobileRenewalDetailView(
                renewsAt: renewsAt,
                onClose: { navigator.dismiss() }
            )
        }
    }
    
    /// Where what the user did on the mobile usage screen leads: a Bundle pushes its detail, the renewal opens over the
    /// whole Dashboard.
    private static func handleMobileUsageOutputNavigation(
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
