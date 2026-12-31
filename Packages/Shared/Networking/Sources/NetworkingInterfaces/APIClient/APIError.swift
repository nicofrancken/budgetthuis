import Foundation

/// Failures of an API call that are not transport failures. Transport failures (`HTTPError`: no
/// connection, timeout, cancellation, ...) are thrown by the underlying `HTTPClient` unchanged.
public enum APIError: Error, Sendable, Equatable {
    /// The server answered with a status outside 2xx. The body is kept so callers can read the server's
    /// error payload.
    case unsuccessful(statusCode: Int, body: Data)
    /// The request's body could not be encoded as JSON. Nothing was sent.
    case invalidRequestBody
    /// The response payload is not valid JSON for the request's `Response` (an empty body included).
    case invalidResponseBody
}
