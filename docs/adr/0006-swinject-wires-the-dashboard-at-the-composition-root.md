---
status: accepted, supersedes the dependencies struct of ADR 0005
---

# Swinject wires the Dashboard at the composition root; views never see the container

The app builds a Swinject `Container`, registers the shared services (`JSONAPIClient`, `UserDefaultsPersistentStorage` and a `UsageAPIConfiguration` that holds the base URL) as `.container` scope, applies the package's public `DashboardAssembly`, and passes a `Resolver` to `DashboardCoordinatorView(resolver:)`. This replaces `DashboardDependencies`. `DashboardAssembly` composes one internal assembly per Section (`MobileAssembly` in `Sections/Mobile`), which registers that Section's data sources and repository as transient. `UsageAPIConfiguration` is public, because the app supplies it.

The coordinator gets its screens from an internal `DashboardCoordinatorResolving` protocol, which `DashboardCoordinatorResolver` implements; the coordinator is given one in its initialiser, so a test passes a generated mock. The implementation receives the `Resolver` in its initialiser and has a method per screen: `resolveMobileUsageViewModel(output:)`, `resolveMobileUsageView(viewModel:)`, the two bundle detail views and the renewal view. Each method resolves what that screen needs from the `Resolver` when the coordinator asks for it, and takes the runtime values as typed parameters. The coordinator never resolves anything itself. We chose this over registering a screen factory per Section in the container: the container then only holds the things that have no runtime input, and the one type that knows how the Dashboard's screens are built is the one that holds the `Resolver`. The detail methods only call an initialiser today, because those screens have no dependencies; when one needs the repository, only this type changes.

The rules that follow:

- Only `DashboardCoordinatorResolver` resolves. Views and view models keep their explicit initialisers and never receive a `Resolver`, so a dependency is visible in the type that needs it and a test builds it without a container.
- Nothing that takes a runtime argument is registered with an argument. The overview's `output` closure, a `MobileBundle` and `renewsAt` are passed to the resolver's methods, which the compiler checks. A wrong or missing argument to `resolve(_:argument:)` returns `nil` at runtime; we saw this in a spike.
- The coordinator still builds `MobileUsageViewModel` once and holds it in `@State` (ADR 0005). The container never hands out a view model that has to outlive its screen.
- Every resolve goes through one helper that stops with the type's name when a registration is missing, and each assembly has a test that applies it with fake shared services and resolves everything it registered.

We rejected letting the container supply whole views (`resolve(MobileUsageView.self, argument: output)`): it gives up compile-time checking for every screen with a runtime input, and it brings back the "coordinator holds the view" rule that ADR 0005 removed, with the view model hidden inside the view. We rejected a container used only inside the app with the plain `DashboardDependencies` struct as the seam: the package's internal types would then need an assembly in the app, which can't see them.

The cost is a third-party dependency in the app and the package, and a dependency graph that is checked when the app runs and in the graph tests, not by the compiler. The spike compiled in Swift 6 language mode with `@MainActor` types registered from a `@MainActor` context; the first build in the real target confirms it.
