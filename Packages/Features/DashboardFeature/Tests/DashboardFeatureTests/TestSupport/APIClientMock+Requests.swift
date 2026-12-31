import NetworkingInterfaces
@testable import DashboardFeature

extension APIClientMock {
    /// The requests that were sent and asked for a response, in order. The generated mock keeps them as `Any`.
    var requests: [any APIRequest] {
        sendDecodingResponseReceivedInvocations.compactMap { $0 as? any APIRequest }
    }
}
