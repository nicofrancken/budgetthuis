import Foundation

/// Sends `APIRequest`s to a JSON API.
///
/// The `sourcery` comments are for the generated mock of the test targets: the two overloads need a name each, because
/// the mock names its members after the method (ADR 0003).
/// sourcery: AutoMockable
public protocol APIClient: Sendable {
    /// Sends a request without a response capability: succeeds on any 2xx and ignores the payload.
    /// sourcery: methodName = sendIgnoringResponse
    func send<R: APIRequest>(_ request: R) async throws

    /// Sends a request and returns its decoded response. The result is discardable for callers that only
    /// care that the request succeeded.
    /// sourcery: methodName = sendDecodingResponse
    @discardableResult
    func send<R: APIRequestResponseDecoding>(_ request: R) async throws -> R.Response
}
