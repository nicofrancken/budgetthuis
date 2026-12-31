import Foundation
import NetworkingInterfaces

/// `HTTPClient` that sends requests through a `URLSession`.
public struct URLSessionHTTPClient: HTTPClient {
    private let urlSession: URLSession

    /// - Parameter urlSession: The session that sends the requests. Inject one with a custom configuration
    ///   (timeouts, caching, `URLProtocol` stubs) when the default is not enough.
    public init(urlSession: URLSession = .shared) {
        self.urlSession = urlSession
    }

    public func send(_ request: HTTPRequest) async throws -> HTTPResponse {
        let urlRequest = makeURLRequest(from: request)
        let data: Data
        let response: URLResponse
        
        do {
            (data, response) = try await urlSession.data(for: urlRequest)
        } catch let error as URLError {
            throw map(error)
        }
        
        guard let http = response as? HTTPURLResponse else { throw HTTPError.invalidResponse }
        
        return HTTPResponse(
            statusCode: http.statusCode,
            headers: headers(of: http),
            body: data
        )
    }

    private func makeURLRequest(from request: HTTPRequest) -> URLRequest {
        var urlRequest = URLRequest(url: request.url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.httpBody = request.body
        
        for (name, value) in request.headers {
            urlRequest.setValue(value, forHTTPHeaderField: name)
        }
        
        if let timeout = request.timeout {
            urlRequest.timeoutInterval = timeout
        }
        
        return urlRequest
    }

    private func headers(of response: HTTPURLResponse) -> [String: String] {
        var result: [String: String] = [:]
        
        for (key, value) in response.allHeaderFields {
            if let key = key as? String, let value = value as? String {
                result[key] = value
            }
        }
        
        return result
    }

    private func map(_ error: URLError) -> HTTPError {
        switch error.code {
        case .cancelled: .cancelled
        case .timedOut: .timedOut
        default: .transport(error)
        }
    }
}
