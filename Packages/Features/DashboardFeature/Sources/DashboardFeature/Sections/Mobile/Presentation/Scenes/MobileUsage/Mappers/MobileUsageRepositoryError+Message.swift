import Foundation
import Localization

extension MobileUsageRepositoryError {
    var message: String {
        switch self {
        case .offline: localized("error.offline")
        case .server: localized("error.server")
        case .decoding: localized("error.decoding")
        }
    }
}
