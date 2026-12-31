import Foundation

/// Failures that happen before a response is available.
public enum HTTPError: Error, Sendable, Equatable {
    case invalidResponse
    case cancelled
    case timedOut
    case transport(URLError)
}
