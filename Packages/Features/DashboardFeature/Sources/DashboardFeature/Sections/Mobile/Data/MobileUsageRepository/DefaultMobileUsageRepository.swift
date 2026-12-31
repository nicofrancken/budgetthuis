import Foundation

/// `MobileUsageRepository` backed by a `MobileUsageDataSource` (the API) and a `MobileSubscriptionSelectionDataSource`
/// (what survives a relaunch). The data source delivers DTOs; the repository maps them to domain models.
final class DefaultMobileUsageRepository: MobileUsageRepository {    
    private let mobileUsageDataSource: any MobileUsageDataSource
    private let mobileSubscriptionSelectionDataSource: any MobileSubscriptionSelectionDataSource
    private let mapper = MobileUsageDataMapper()
    private let errorMapper = MobileUsageDataSourceErrorMapper()

    init(
        mobileUsageDataSource: any MobileUsageDataSource,
        mobileSubscriptionSelectionDataSource: any MobileSubscriptionSelectionDataSource
    ) {
        self.mobileUsageDataSource = mobileUsageDataSource
        self.mobileSubscriptionSelectionDataSource = mobileSubscriptionSelectionDataSource
    }

    /// - Throws: `MobileUsageRepositoryError` for a failure of the data source, and any other error (such as
    ///   `CancellationError`) unchanged.
    func fetchMobileUsageData() async throws -> MobileUsageData {
        do {
            return mapper.map(try await mobileUsageDataSource.fetchMobileUsageData())
        } catch let error as MobileUsageDataSourceError {
            throw errorMapper.map(error)
        }
    }

    func loadSelectedSubscriptionID() -> MobileSubscription.ID? {
        mobileSubscriptionSelectionDataSource.loadSelectedSubscriptionID()
    }

    func saveSelectedSubscriptionID(_ id: MobileSubscription.ID?) {
        mobileSubscriptionSelectionDataSource.saveSelectedSubscriptionID(id)
    }
}
