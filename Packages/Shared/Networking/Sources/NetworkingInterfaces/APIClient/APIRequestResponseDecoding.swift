import Foundation

/// A request whose response payload is decoded from JSON into `Response`.
public protocol APIRequestResponseDecoding: APIRequest {
    associatedtype Response: Decodable & Sendable
}
