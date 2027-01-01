import Testing
@testable import Navigation

private enum TestRoute: Route {
	case first
	case second

	var id: Self { self }
}

@MainActor
struct NavigatorTests {
	@Test("Navigate with push style appends route to path")
	func navigateWithPushStyleAppendsRouteToPath() {
		let navigator = Navigator<TestRoute>()

		navigator.navigate(to: .first)
		navigator.navigate(to: .second, navigationStyle: .push)

		#expect(navigator.path.count == 2)
	}

	@Test("Navigate with overriding root style replaces path with one route")
	func navigateWithOverridingRootStyleReplacesPathWithOneRoute() {
		let navigator = Navigator<TestRoute>()
		navigator.navigate(to: .first)
		navigator.navigate(to: .first)

		navigator.navigate(to: .second, navigationStyle: .overridingRoot)

		#expect(navigator.path.count == 1)
	}

	@Test("Navigate with present styles sets sheet and full screen cover")
	func navigateWithPresentStylesSetsSheetAndFullScreenCover() {
		let navigator = Navigator<TestRoute>()

		navigator.navigate(to: .first, navigationStyle: .presentSheet)
		navigator.navigate(to: .second, navigationStyle: .presentFullScreenCover)

		#expect(navigator.presentedSheet == .first)
		#expect(navigator.fullScreenCover == .second)
		#expect(navigator.path.isEmpty)
	}

	@Test("Dismiss clears sheet and full screen cover")
	func dismissClearsSheetAndFullScreenCover() {
		let navigator = Navigator<TestRoute>(presentedSheet: .first, fullScreenCover: .second)

		navigator.dismiss()

		#expect(navigator.presentedSheet == nil)
		#expect(navigator.fullScreenCover == nil)
	}

	@Test("Pop removes top route and does nothing when path is empty")
	func popRemovesTopRouteAndDoesNothingWhenPathIsEmpty() {
		let navigator = Navigator<TestRoute>()
		navigator.pop()
		navigator.navigate(to: .first)
		navigator.navigate(to: .second)

		navigator.pop()

		#expect(navigator.path.count == 1)
	}

	@Test("Pop to root empties path")
	func popToRootEmptiesPath() {
		let navigator = Navigator<TestRoute>()
		navigator.navigate(to: .first)
		navigator.navigate(to: .second)

		navigator.popToRoot()

		#expect(navigator.path.isEmpty)
	}
}
