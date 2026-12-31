import Combine
import SwiftUI

public struct NavigatorCoordinatorView<
	Root: View,
	R: Route,
	Nav: Navigator<R>,
	NavContext: Observable & AnyObject,
	Destination: View
>: View {
	@State private var navigator: Nav
	@State private var navigationContext: NavContext
	
	private let root: Root
	
	@ViewBuilder
	private var destinationView: @MainActor @Sendable (R) -> Destination
	
	public init(
		navigator: Nav,
		navigationContext: NavContext,
		@ViewBuilder root: () -> Root,
		@ViewBuilder destinationView: @MainActor @Sendable @escaping (R) -> Destination
	) {
		self._navigator = State(wrappedValue: navigator)
		self._navigationContext = State(wrappedValue: navigationContext)
		self.root = root()
		self.destinationView = destinationView
	}
	
	public init(
		navigator: Nav,
		@ViewBuilder root: () -> Root,
		@ViewBuilder destinationView: @MainActor @Sendable @escaping (R) -> Destination
	) where NavContext == EmptyNavigationContext {
		self._navigator = State(wrappedValue: navigator)
		self._navigationContext = State(wrappedValue: EmptyNavigationContext())
		self.root = root()
		self.destinationView = destinationView
	}
	
	public var body: some View {
		NavigationStack(path: $navigator.path) {
			root
				.navigationDestination(for: R.self) { route in
					destinationView(route)
				}
				.sheet(item: $navigator.presentedSheet) { route in
					destinationView(route)
				}
				.fullScreenCover(item: $navigator.fullScreenCover) { route in
					destinationView(route)
				}
				.environment(navigator)
				.environment(navigationContext)
		}
	}
}

public final class EmptyNavigationContext: Observable { /* No-op */ }
