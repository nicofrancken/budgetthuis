import Testing
@testable import DashboardFeature

struct MobileUsageDataSourceErrorMapperTests {
    @Test("Map for each data source error returns matching repository error", arguments: [
        (MobileUsageDataSourceError.offline, MobileUsageRepositoryError.offline),
        (.server, .server),
        (.decoding, .decoding),
    ])
    func mapForEachDataSourceErrorReturnsMatchingRepositoryError(error: MobileUsageDataSourceError, expected: MobileUsageRepositoryError) {
        let sut = Environment().makeSut()
        #expect(sut.map(error) == expected)
    }
}

private struct Environment {
    func makeSut() -> MobileUsageDataSourceErrorMapper {
        MobileUsageDataSourceErrorMapper()
    }
}
