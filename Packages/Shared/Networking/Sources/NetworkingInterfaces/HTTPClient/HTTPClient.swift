import Foundation

/// Sends requests and returns responses of any status code.
public protocol HTTPClient: Sendable {
    func send(_ request: HTTPRequest) async throws -> HTTPResponse
}
