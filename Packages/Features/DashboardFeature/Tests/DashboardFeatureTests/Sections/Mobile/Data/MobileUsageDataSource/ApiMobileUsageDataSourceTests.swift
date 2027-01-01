import Foundation
import NetworkingInterfaces
import Testing
@testable import DashboardFeature

struct ApiMobileUsageDataSourceTests {
    @Test("Fetch mobile usage data returns subscriptions of response")
    func fetchMobileUsageDataReturnsSubscriptionsOfResponse() async throws {
        let dto = makeUsageDTO(["a", "b"])
        let env = Environment(responding: .success(.init(customer: .init(subscriptions: dto.subscriptions))))
        #expect(try await env.makeSut().fetchMobileUsageData() == dto)
    }

    @Test("Fetch mobile usage data sends get request to mobile usage endpoint of base URL")
    func fetchMobileUsageDataSendsGetRequestToMobileUsageEndpointOfBaseURL() async throws {
        let env = Environment(responding: .success(.init(customer: .init(subscriptions: []))))
        _ = try await env.makeSut().fetchMobileUsageData()
        let request = try #require(env.apiClient.requests.first)
        #expect(env.apiClient.requests.count == 1)
        #expect(request.url == URL(string: "https://example.invalid/mock/v1/mobile-usage"))
        #expect(request.method == .get)
    }

    @Test("Fetch mobile usage data for each API error throws matching data source error", arguments: [
        (APIError.unsuccessful(statusCode: 500, body: Data()), MobileUsageDataSourceError.server),
        (.unsuccessful(statusCode: 404, body: Data()), .server),
        (.invalidRequestBody, .server),
        (.invalidResponseBody, .decoding),
    ])
    func fetchMobileUsageDataForEachAPIErrorThrowsMatchingDataSourceError(error: APIError, expected: MobileUsageDataSourceError) async {
        let env = Environment(responding: .failure(error))
        await #expect(throws: expected) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test("Fetch mobile usage data for each HTTP error throws matching data source error", arguments: [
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
    func fetchMobileUsageDataForEachHTTPErrorThrowsMatchingDataSourceError(error: HTTPError, expected: MobileUsageDataSourceError) async {
        let env = Environment(responding: .failure(error))
        await #expect(throws: expected) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test("Fetch mobile usage data when request is cancelled throws cancellation error")
    func fetchMobileUsageDataWhenRequestIsCancelledThrowsCancellationError() async {
        let env = Environment(responding: .failure(HTTPError.cancelled))
        await #expect(throws: CancellationError.self) { try await env.makeSut().fetchMobileUsageData() }
    }

    @Test("Fetch mobile usage data when task is cancelled sends no request")
    func fetchMobileUsageDataWhenTaskIsCancelledSendsNoRequest() async {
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
