import SwiftUI
import Combine

/// A destination used by `Navigator`.
public protocol Route: Sendable, Hashable, Identifiable, Equatable {}

public enum NavigationStyle {
	case push
	case presentSheet
	case presentFullScreenCover
	case overridingRoot
}

/// A small-flow navigator backed by `NavigationPath`.
@MainActor
@Observable
public final class Navigator<R: Route> {

	/// The current navigation stack.
	public var path: NavigationPath

	/// The currently presented sheet route.
	public var presentedSheet: R?
	/// The currently presented fullScreenCover
	public var fullScreenCover: R?

	public init(
		path: NavigationPath = NavigationPath(),
		presentedSheet: R? = nil,
		fullScreenCover: R? = nil
	) {
		self.path = path
		self.presentedSheet = presentedSheet
		self.fullScreenCover = fullScreenCover
	}

	/// Navigates to a route.
	public func navigate(to route: R, navigationStyle: NavigationStyle = .push) {
		switch navigationStyle {
		case .push:
			path.append(route)
		case .presentSheet:
			presentedSheet = route
		case .presentFullScreenCover:
			fullScreenCover = route
		case .overridingRoot:
			path = NavigationPath([route])
		}
	}

	/// Pops the top route.
	public func pop() {
		guard !path.isEmpty else { return }
		path.removeLast()
	}

	/// Clears the navigation stack.
	public func popToRoot() {
		path.removeLast(path.count)
	}

	/// Dismisses the current sheet.
	public func dismiss() {
		presentedSheet = nil
		fullScreenCover = nil
	}
}
