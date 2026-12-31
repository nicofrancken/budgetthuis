import Foundation

/// Serves the fixtures for every request to `mock.budgetthuis.invalid`. The scenario is the
/// first path component: `https://mock.budgetthuis.invalid/<scenario>/v1/mobile-usage`.
public final class MockMobileUsageProtocol: URLProtocol, @unchecked Sendable {
    static let host = "mock.budgetthuis.invalid"

    public static func baseURL(for scenario: MockScenario) -> URL {
        URL(string: "https://\(host)/\(scenario.rawValue)")!
    }

    public static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockMobileUsageProtocol.self]
        return URLSession(configuration: configuration)
    }

    private var loadTask: Task<Void, Never>?

    public override class func canInit(with request: URLRequest) -> Bool {
        request.url?.host == host
    }

    public override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    public override func startLoading() {
        guard let url = request.url else { return }
        let scenario = url.pathComponents.dropFirst().first.flatMap(MockScenario.init(rawValue:)) ?? .normal

        let box = UncheckedBox(value: self)
        loadTask = Task {
            if scenario == .slow {
                try? await Task.sleep(for: .seconds(2))
            }
            guard !Task.isCancelled else { return }
            let `self` = box.value

            let status = scenario == .error ? 500 : 200
            let body = scenario == .error ? Data() : Data(MockFixtures.json(for: scenario).utf8)
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": "application/json"])!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: body)
            client?.urlProtocolDidFinishLoading(self)
        }
    }

    public override func stopLoading() {
        loadTask?.cancel()
    }
}
