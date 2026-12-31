import Foundation

/// Where the usage API lives. The app registers it next to the shared services (see `AppDependencies`), because a bare
/// `URL` in the container could be any URL.
public struct UsageAPIConfiguration: Sendable {
    let baseURL: URL

    public init(baseURL: URL) {
        self.baseURL = baseURL
    }
}
