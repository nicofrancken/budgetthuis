import Foundation
import NetworkingInterfaces

/// A scripted `HTTPClient`: answers come from a queue (the last one repeats), every request is recorded.
final class MockHTTPClient: HTTPClient, @unchecked Sendable {
    private let lock = NSLock()
    private var script: [Result<HTTPResponse, HTTPError>] = []
    private var recorded: [HTTPRequest] = []

    var requests: [HTTPRequest] { lock.withLock { recorded } }
    var lastRequest: HTTPRequest? { requests.last }

    func queue(_ results: Result<HTTPResponse, HTTPError>...) {
        lock.withLock { script = results }
    }

    /// Answers with a status and a UTF-8 body.
    func respond(_ status: Int = 200, _ body: String = "") {
        queue(.success(HTTPResponse(statusCode: status, body: Data(body.utf8))))
    }

    func send(_ request: HTTPRequest) async throws -> HTTPResponse {
        let next: Result<HTTPResponse, HTTPError> = lock.withLock {
            recorded.append(request)
            guard !script.isEmpty else { return .success(HTTPResponse(statusCode: 200)) }
            return script.count > 1 ? script.removeFirst() : script[0]
        }
        return try next.get()
    }
}
