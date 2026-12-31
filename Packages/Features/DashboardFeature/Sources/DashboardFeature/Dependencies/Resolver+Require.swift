import Swinject

extension Resolver {
    /// Resolves a registration that has to exist. A missing one is a mistake in an assembly, not a state to handle, so it
    /// stops with the name of the type. The graph test of each assembly catches it before the app does.
    func require<Service>(_ type: Service.Type) -> Service {
        guard let service = resolve(type) else {
            fatalError("No registration for \(type). Is the assembly that registers it applied?")
        }
        return service
    }
}
