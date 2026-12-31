import Foundation
import NetworkingInterfaces

/// Fetches usage from the API behind the injected `APIClient`. It knows nothing about URLSession:
/// the app decides how requests are sent (see `AppEnvironment`).
final class ApiMobileUsageDataSource: MobileUsageDataSource {
    private let baseURL: URL
    private let apiClient: any APIClient

    init(baseURL: URL, apiClient: any APIClient) {
        self.baseURL = baseURL
        self.apiClient = apiClient
    }

    func fetchMobileUsageData() async throws -> MobileUsageDataDTO {
        do {
            try Task.checkCancellation()
            
            return try await apiClient.send(MobileUsageEndpoint.Get.Request(baseURL: baseURL)).data
        } catch let error as APIError {
            throw map(error)
        } catch let error as HTTPError {
            throw try map(error)
        }
    }

    private func map(_ error: APIError) -> MobileUsageDataSourceError {
        switch error {
        case .unsuccessful, .invalidRequestBody: .server
        case .invalidResponseBody: .decoding
        }
    }

    /// Cancellation stays a `CancellationError` so the view model can ignore it.
    private func map(_ error: HTTPError) throws -> MobileUsageDataSourceError {
        switch error {
        case .cancelled:
            throw CancellationError()
        case .timedOut:
            return .offline
        case .transport(let urlError):
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .cannotConnectToHost,
                 .cannotFindHost, .dnsLookupFailed, .internationalRoamingOff:
                return .offline
            default:
                return .server
            }
        case .invalidResponse:
            return .server
        }
    }
}
