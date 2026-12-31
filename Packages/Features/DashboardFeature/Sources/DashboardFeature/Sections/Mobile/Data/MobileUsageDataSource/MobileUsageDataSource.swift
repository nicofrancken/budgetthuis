import Foundation

enum MobileUsageDataSourceError: Error, Equatable, Sendable {
    case offline
    case server
    case decoding
}

/// sourcery: AutoMockable
protocol MobileUsageDataSource: Sendable {
    func fetchMobileUsageData() async throws -> MobileUsageDataDTO
}
