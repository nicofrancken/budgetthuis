import Foundation
import Testing
import NetworkingInterfaces
@testable import NetworkingImplementation

@Suite("URLSessionHTTPClient", .serialized)
struct URLSessionHTTPClientTests {
    private let url = URL(string: "https://example.invalid/v1/things")!

    // MARK: Request

    @Test("Send with request passes method URL headers body and timeout to session")
    func sendWithRequestPassesMethodURLHeadersBodyAndTimeoutToSession() async throws {
        let seen = Seen()
        let sut = makeSut { request in
            seen.request = request
            return (response(for: request.url!, status: 200), Data())
        }

        _ = try await sut.send(HTTPRequest(
            url: url,
            method: .post,
            headers: ["Authorization": "Bearer abc", "Accept": "application/json"],
            body: Data("payload".utf8),
            timeout: 5
        ))

        let request = try #require(seen.request)
        #expect(request.url == url)
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer abc")
        #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")
        #expect(request.httpBody == Data("payload".utf8))
        #expect(request.timeoutInterval == 5)
    }

    @Test("Send without timeout keeps session default timeout")
    func sendWithoutTimeoutKeepsSessionDefaultTimeout() async throws {
        let seen = Seen()
        let sut = makeSut { request in
            seen.request = request
            return (response(for: request.url!, status: 200), Data())
        }

        _ = try await sut.send(HTTPRequest(url: url))

        #expect(seen.request?.timeoutInterval == URLRequest(url: url).timeoutInterval)
        #expect(seen.request?.httpMethod == "GET")
    }

    // MARK: Response

    @Test("Send returns status code headers and body of response")
    func sendReturnsStatusCodeHeadersAndBodyOfResponse() async throws {
        let sut = makeSut { request in
            (response(for: request.url!, status: 201, headers: ["X-Request-Id": "42"]), Data("created".utf8))
        }

        let result = try await sut.send(HTTPRequest(url: url))

        #expect(result.statusCode == 201)
        #expect(result.value(forHeader: "x-request-id") == "42")
        #expect(result.body == Data("created".utf8))
    }

    @Test("Send with status outside success range returns response")
    func sendWithStatusOutsideSuccessRangeReturnsResponse() async throws {
        let sut = makeSut { request in
            (response(for: request.url!, status: 503), Data("down".utf8))
        }

        let result = try await sut.send(HTTPRequest(url: url))

        #expect(result.statusCode == 503)
        #expect(!result.isSuccess)
        #expect(result.body == Data("down".utf8))
    }

    @Test("Send with non HTTP answer throws invalid response")
    func sendWithNonHTTPAnswerThrowsInvalidResponse() async {
        let sut = makeSut { request in
            (URLResponse(url: request.url!, mimeType: nil, expectedContentLength: 0, textEncodingName: nil), Data())
        }

        await #expect(throws: HTTPError.invalidResponse) {
            try await sut.send(HTTPRequest(url: url))
        }
    }

    // MARK: Errors

    @Test("Send when request is cancelled throws cancelled")
    func sendWhenRequestIsCancelledThrowsCancelled() async {
        let sut = makeSut { _ in throw URLError(.cancelled) }

        await #expect(throws: HTTPError.cancelled) {
            try await sut.send(HTTPRequest(url: url))
        }
    }

    @Test("Send when request takes too long throws timed out")
    func sendWhenRequestTakesTooLongThrowsTimedOut() async {
        let sut = makeSut { _ in throw URLError(.timedOut) }

        await #expect(throws: HTTPError.timedOut) {
            try await sut.send(HTTPRequest(url: url))
        }
    }

    @Test("Send for each other URLError throws transport error with same code", arguments: [
        URLError.Code.notConnectedToInternet, .cannotFindHost, .networkConnectionLost, .badServerResponse,
    ])
    func sendForEachOtherURLErrorThrowsTransportErrorWithSameCode(code: URLError.Code) async {
        let sut = makeSut { _ in throw URLError(code) }

        // URLSession adds its own user info to the error, so the code is what identifies it.
        do {
            _ = try await sut.send(HTTPRequest(url: url))
            Issue.record("Expected a transport error")
        } catch let HTTPError.transport(error) {
            #expect(error.code == code)
        } catch {
            Issue.record("Expected a transport error, got \(error)")
        }
    }

    // MARK: Support

    private func makeSut(handler: @escaping StubURLProtocol.Handler) -> URLSessionHTTPClient {
        URLSessionHTTPClient(urlSession: StubURLProtocol.makeSession(handler: handler))
    }
}

private func response(for url: URL, status: Int, headers: [String: String] = [:]) -> HTTPURLResponse {
    HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers)!
}

/// What the stubbed protocol saw, read back by the test after the request.
private final class Seen: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: URLRequest?

    var request: URLRequest? {
        get { lock.withLock { stored } }
        set { lock.withLock { stored = newValue } }
    }
}
