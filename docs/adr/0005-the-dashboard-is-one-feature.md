---
status: accepted, supersedes ADR 0002 and ADR 0004; the dependencies struct is superseded by ADR 0006
---

# The Dashboard is one feature; its Sections are folders, not packages

`DashboardFeature` is one package with one target. The Dashboard shell (`DashboardView`, `DashboardCoordinatorView`, `DashboardRoute`) and each Section (`Mobile`, `Energy`, `InternetAndTV`) live in it, and every Section keeps its own `Data`/`Domain`/`Presentation` folders. The app sees one public concrete `DashboardCoordinatorView`, built from a small public dependencies struct that holds the shared services (`apiClient`, `storage`, `baseURL`). Everything else is `internal`: the repository, the view models, the views and the domain types such as `MobileBundle` and `CalendarDay`.

This replaces the factory protocol of ADR 0002 and the interface/implementation split of ADR 0004. Both existed so the app could depend on a feature without seeing its internals. The Dashboard shell is the only consumer of the Sections and it owns the `NavigationStack` above all of them, so a pushed screen replaces the whole Dashboard, header included. Putting the shell and the Sections on opposite sides of a package boundary cost a public API that grew with every screen, public domain types with public initialisers, `AnyView` for every screen the factory returned (which loses SwiftUI's type information), and a generated mock of the factory. We chose to remove the boundary over making it type-safe with associated view types per screen: the generics would have spread into `AppDependencies`, `DashboardDependencies` and the coordinator, to protect a boundary that has one consumer. `some View` cannot be the return type of a protocol requirement, so a protocol would have needed those associated types.

We rejected moving only the coordinator into `MobileUsageFeature`: a feature package would then own the navigation and the header of the Dashboard, and the other Sections.

The rules that remain:

- Whoever must outlive a screen holds that screen's view model. The coordinator builds `MobileUsageViewModel` once in `init` and holds it in `@State`, so what it loaded survives the Dashboard switching sections. The view takes it as `let viewModel`, because it does not own it. A view model must never be created inline in `destination(for:)` or in a root closure: SwiftUI can evaluate those again and the state would be lost. A view model that does not have to outlive its screen is built by the view that shows it and owned in `@State`.
- A view model reports what the user did (`bundleSelected`, `renewalSelected`), never where to go. The coordinator decides the route and how it is presented.
- Previews and tests fake the repository (`MobileUsageRepository`), the seam that ADR 0004 gave to a fake factory.

The cost is that the compiler no longer enforces the boundaries between Sections: they are a convention of the folders. When a Section needs its own ownership or compile times call for it, split it into a target of the same package, not a package of its own. The tests use `@testable import DashboardFeature`.
