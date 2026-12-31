import Foundation
import NetworkingInterfaces

/// The JSON implementation of `APIClient`, on top of any `HTTPClient`.
///
/// It owns the JSON concerns only: encoding the body, setting `Content-Type`, checking the status and
/// decoding the payload. Everything transport-related (timeouts, retries, redirects) stays in the injected
/// `HTTPClient`, and its errors propagate unchanged.
public struct JSONAPIClient: APIClient {
    private let httpClient: any HTTPClient
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    /// - Parameters:
    ///   - encoder: Encodes request bodies, e.g. one with a key strategy.
    ///   - decoder: Decodes response payloads.
    ///
    /// The client shares the instances you pass and does not copy them, so configure them before creating the
    /// client and do not change them afterwards.
    public init(
        httpClient: any HTTPClient,
        encoder: JSONEncoder = JSONEncoder(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.httpClient = httpClient
        self.encoder = encoder
        self.decoder = decoder
    }

    public func send<R: APIRequest>(_ request: R) async throws {
        _ = try await perform(request)
    }

    @discardableResult
    public func send<R: APIRequestResponseDecoding>(_ request: R) async throws -> R.Response {
        let response = try await perform(request)
        do {
            return try decoder.decode(R.Response.self, from: response.body)
        } catch {
            throw APIError.invalidResponseBody
        }
    }

    // MARK: - Shared steps

    /// Encodes, sends and checks the status: the part every request has in common.
    private func perform(_ request: some APIRequest) async throws -> HTTPResponse {
        let response = try await httpClient.send(try makeHTTPRequest(for: request))
        guard response.isSuccess else {
            throw APIError.unsuccessful(statusCode: response.statusCode, body: response.body)
        }
        return response
    }

    private func makeHTTPRequest(for request: some APIRequest) throws -> HTTPRequest {
        var headers = request.headers
        var body: Data?
        // Body support is a capability of the request, found by conformance rather than by overload, so a
        // request still sends its body when it reaches the client through generic code.
        if let bodyRequest = request as? any APIRequestBodyEncoding {
            body = try encodeBody(of: bodyRequest)
            if !headers.keys.contains(where: { $0.caseInsensitiveCompare("Content-Type") == .orderedSame }) {
                headers["Content-Type"] = "application/json"
            }
        }
        return HTTPRequest(url: request.url, method: request.method, headers: headers, body: body, timeout: request.timeout)
    }

    private func encodeBody(of request: some APIRequestBodyEncoding) throws -> Data {
        do {
            return try encoder.encode(request.body)
        } catch {
            throw APIError.invalidRequestBody
        }
    }
}
