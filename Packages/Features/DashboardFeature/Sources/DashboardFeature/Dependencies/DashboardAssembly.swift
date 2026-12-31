import Swinject

/// Registers what the Dashboard builds itself from: one assembly per Section. The app applies this one and registers the
/// shared services it needs (`APIClient`, `PersistentStorage` and `UsageAPIConfiguration`) in the same container.
public struct DashboardAssembly: Assembly {
    public init() {}

    public func assemble(container: Container) {
        MobileAssembly().assemble(container: container)
    }
}
