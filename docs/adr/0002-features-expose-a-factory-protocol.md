---
status: superseded by ADR 0005
---

# A feature exposes a factory protocol; the app never sees its data layer

Each feature package (starting with `MobileUsageFeature`) exposes one `…FeatureFactory` protocol with a default implementation. The factory takes the shared low-level services (`apiClient`, `storage`, `baseURL`), builds the feature's own repository and data sources, and vends the view model and every screen. The app wires the factory and nothing else. Repositories, data sources and views are `internal`; coordinators receive only the factories they need, grouped in a plain per-coordinator struct such as `DashboardDependencies`.

We chose this over letting the app build the repository, because the app then depended on the feature's internals and every coordinator could reach every dependency. We chose a protocol over a concrete factory type so a coordinator can later be previewed or tested with a fake factory, without mocking `URLSession`. We rejected a per-coordinator resolver protocol: it added a type per dependency for one repository.

The cost is a public API on each feature that grows with its screens (a `make…` method each), and `AnyView` for screens returned through the protocol. A new feature has to ship a factory before the app can use it.

View model lifetime follows one rule. A view model that must outlive its screen (the Dashboard's `MobileUsageViewModel`, which keeps its loaded usage while the user switches sections) is built by the coordinator once in `init` and held in `@State`. Every other view model is built by the factory inside the vended view and owned by that view in `@State`, so it is discarded when the screen goes away and the coordinator never sees it. A view model must never be created inline in a coordinator's `destination(for:)` or root closure: SwiftUI can evaluate those again and the state would be lost.

ADR 0004 splits the feature into an interface and an implementation. The factory then returns the overview as an `AnyView` that holds its view model, instead of the concrete `MobileUsageViewModel`; the coordinator still builds it once and holds it in `@State`.
