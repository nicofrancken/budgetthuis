import Testing
@testable import Navigation

private enum TestRoute: Route {
	case first
	case second

	var id: Self { self }
}

@MainActor
struct NavigatorTests {
	@Test func pushAppendsToThePath() {
		let navigator = Navigator<TestRoute>()

		navigator.navigate(to: .first)
		navigator.navigate(to: .second, navigationStyle: .push)

		#expect(navigator.path.count == 2)
	}

	@Test func overridingTheRootReplacesThePathWithOneRoute() {
		let navigator = Navigator<TestRoute>()
		navigator.navigate(to: .first)
		navigator.navigate(to: .first)

		navigator.navigate(to: .second, navigationStyle: .overridingRoot)

		#expect(navigator.path.count == 1)
	}

	@Test func presentingSetsTheSheetOrTheFullScreenCover() {
		let navigator = Navigator<TestRoute>()

		navigator.navigate(to: .first, navigationStyle: .presentSheet)
		navigator.navigate(to: .second, navigationStyle: .presentFullScreenCover)

		#expect(navigator.presentedSheet == .first)
		#expect(navigator.fullScreenCover == .second)
		#expect(navigator.path.isEmpty)
	}

	@Test func dismissClearsBothPresentations() {
		let navigator = Navigator<TestRoute>(presentedSheet: .first, fullScreenCover: .second)

		navigator.dismiss()

		#expect(navigator.presentedSheet == nil)
		#expect(navigator.fullScreenCover == nil)
	}

	@Test func popRemovesTheTopRouteAndIgnoresAnEmptyPath() {
		let navigator = Navigator<TestRoute>()
		navigator.pop()
		navigator.navigate(to: .first)
		navigator.navigate(to: .second)

		navigator.pop()

		#expect(navigator.path.count == 1)
	}

	@Test func popToRootEmptiesThePath() {
		let navigator = Navigator<TestRoute>()
		navigator.navigate(to: .first)
		navigator.navigate(to: .second)

		navigator.popToRoot()

		#expect(navigator.path.isEmpty)
	}
}
