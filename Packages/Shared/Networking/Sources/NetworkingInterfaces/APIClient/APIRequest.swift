import Foundation

/// A request to a JSON API endpoint. Only `url` is required: a plain `APIRequest` is a GET without a body
/// whose response payload is ignored (only the status is checked).
///
/// Add capabilities by conforming to more protocols, in any combination:
/// - `APIRequestBodyEncoding`: the request sends an `Encodable` body, encoded as JSON.
/// - `APIRequestResponseDecoding`: the response payload is decoded from JSON into a `Decodable` type.
///
/// ```swift
/// struct GetTodo: APIRequest, APIRequestResponseDecoding {               // response only
///     typealias Response = Todo
///     let id: Int
///     var url: URL { URL(string: "https://api.example.com/todos/\(id)")! }
/// }
///
/// struct DeleteTodo: APIRequest {                                        // neither
///     let id: Int
///     var url: URL { URL(string: "https://api.example.com/todos/\(id)")! }
///     var method: HTTPMethod { .delete }
/// }
/// struct CreateTodo: APIRequest, APIRequestBodyEncoding, APIRequestResponseDecoding { ... }   // both
/// ```
public protocol APIRequest: Sendable {
    var url: URL { get }
    /// Defaults to `.get`.
    var method: HTTPMethod { get }
    /// Defaults to none.
    var headers: [String: String] { get }
    /// Overrides the transport's default timeout when set.
    var timeout: TimeInterval? { get }
}

extension APIRequest {
    public var method: HTTPMethod { .get }
    public var headers: [String: String] { [:] }
    public var timeout: TimeInterval? { nil }
}
