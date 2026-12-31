import Testing
@testable import DashboardFeature

struct MobileUsageDataSourceErrorMapperTests {
    @Test(arguments: [
        (MobileUsageDataSourceError.offline, MobileUsageRepositoryError.offline),
        (.server, .server),
        (.decoding, .decoding),
    ])
    func everyDataSourceErrorHasItsRepositoryError(error: MobileUsageDataSourceError, expected: MobileUsageRepositoryError) {
        let sut = Environment().makeSut()
        #expect(sut.map(error) == expected)
    }
}

private struct Environment {
    func makeSut() -> MobileUsageDataSourceErrorMapper {
        MobileUsageDataSourceErrorMapper()
    }
}
