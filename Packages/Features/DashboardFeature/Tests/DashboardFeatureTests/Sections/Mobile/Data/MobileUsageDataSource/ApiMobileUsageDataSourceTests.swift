import Foundation
import NetworkingInterfaces
import Testing
@testable import DashboardFeature

struct ApiMobileUsageDataSourceTests {
    @Test func returnsTheSubscriptionsOfTheResponse() async throws {
        let dto = makeUsageDTO(["a", "b"])
        let env = Environment(responding: .success(.init(customer: .init(subscriptions: dto.subscriptions))))
        #expect(try await env.makeSut().fetchMobileUsageData() == dto)
    }

    @Test func asksTheMobileUsageEndpointOfTheBaseURL() async throws {
        let env = Environment(responding: .success(.init(customer: .init(subscriptions: []))))
        _ = try await env.makeSut().fetchMobileUsageData()
        let request = try #require(env.apiClient.requests.first)
        #expect(env.apiClient.requests.count == 1)
        #expect(request.url == URL(string: "https://example.invalid/mock/v1/mobile-usage"))
        #expect(request.method == .get)
    }

    @Test(arguments: [
        (APIError.unsuccessful(statusCode: 500, body: Data()), MobileUsageDataSourceError.server),
        (.unsuccessful(statusCode: 404, body: Data()), .server),
        (.invalidRequestBody, .server),
        (.invalidResponseBody, .decoding),
    ])
    func anAPIErrorMapsToADataSourceError(error: APIError, expected: MobileUsageDataSourceError) async {
        let env = Environment(responding: .failure(error))
        await #expect(throws: expected) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test(arguments: [
        (HTTPError.timedOut, MobileUsageDataSourceError.offline),
        (.transport(URLError(.notConnectedToInternet)), .offline),
        (.transport(URLError(.networkConnectionLost)), .offline),
        (.transport(URLError(.cannotConnectToHost)), .offline),
        (.transport(URLError(.cannotFindHost)), .offline),
        (.transport(URLError(.dnsLookupFailed)), .offline),
        (.transport(URLError(.internationalRoamingOff)), .offline),
        (.transport(URLError(.badServerResponse)), .server),
        (.invalidResponse, .server),
    ])
    func anHTTPErrorMapsToADataSourceError(error: HTTPError, expected: MobileUsageDataSourceError) async {
        let env = Environment(responding: .failure(error))
        await #expect(throws: expected) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test func aCancelledRequestStaysACancellation() async {
        let env = Environment(responding: .failure(HTTPError.cancelled))
        await #expect(throws: CancellationError.self) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test func aCancelledTaskSendsNothing() async {
        let env = Environment(responding: .success(.init(customer: .init(subscriptions: []))))
        let sut = env.makeSut()
        let task = Task {
            while !Task.isCancelled { await Task.yield() }
            return try await sut.fetchMobileUsageData()
        }
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(env.apiClient.requests.isEmpty)
    }
}

private struct Environment {
    typealias Response = ApiMobileUsageDataSource.MobileUsageEndpoint.Get.Response

    let apiClient = APIClientMock()
    let baseURL = URL(string: "https://example.invalid/mock")!

    /// - Parameter responding: What the API client answers: the response, or the error it throws.
    init(responding result: Result<Response, any Error>) {
        apiClient.sendDecodingResponseClosure = { _ in try result.get() }
    }

    func makeSut() -> ApiMobileUsageDataSource {
        ApiMobileUsageDataSource(baseURL: baseURL, apiClient: apiClient)
    }
}
