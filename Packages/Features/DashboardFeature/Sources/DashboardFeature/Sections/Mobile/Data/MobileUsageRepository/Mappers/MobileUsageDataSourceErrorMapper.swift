struct MobileUsageDataSourceErrorMapper {
    func map(_ error: MobileUsageDataSourceError) -> MobileUsageRepositoryError {
        switch error {
        case .offline: .offline
        case .server: .server
        case .decoding: .decoding
        }
    }
}
