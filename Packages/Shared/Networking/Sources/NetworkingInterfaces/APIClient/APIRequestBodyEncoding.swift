import Foundation

/// A request that sends a JSON body.
public protocol APIRequestBodyEncoding: APIRequest {
    associatedtype Body: Encodable & Sendable
    var body: Body { get }
}
