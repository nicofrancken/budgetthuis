import Foundation
import PersistenceInterface

final class UserDefaultsMobileSubscriptionSelectionDataSource: MobileSubscriptionSelectionDataSource {
    private let storage: any PersistentStorage
    private let selectionKey = "mobileUsage.selectedSubscriptionID"

    init(storage: any PersistentStorage) {
        self.storage = storage
    }

    func loadSelectedSubscriptionID() -> String? {
        try? storage.getValue(String.self, forKey: selectionKey)
    }

    func saveSelectedSubscriptionID(_ id: String?) {
        if let id {
            try? storage.setValue(id, forKey: selectionKey)
        } else {
            storage.removeValue(forKey: selectionKey)
        }
    }
}
