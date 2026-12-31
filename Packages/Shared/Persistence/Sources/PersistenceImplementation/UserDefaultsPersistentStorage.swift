import Foundation
import PersistenceInterface

/// A `PersistentStorage` backed by `UserDefaults`.
///
/// `UserDefaults` is safe to use from any thread but is not `Sendable`, so the storage keeps only the name of the suite and
/// opens the defaults for each call. Every call is atomic, and nothing here is shared or mutated.
///
/// Values are stored as JSON `Data`, so any `Codable` type works, not only property-list types.
public struct UserDefaultsPersistentStorage: PersistentStorage {
    private let suiteName: String?
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    /// - Parameters:
    ///   - suiteName: The defaults suite to keep values in; `nil` uses `UserDefaults.standard`. Pass a suite of its own
    ///     in tests.
    ///   - encoder: Configure it before passing it in and leave it alone afterwards.
    ///   - decoder: Configure it before passing it in and leave it alone afterwards.
    public init(suiteName: String? = nil, encoder: JSONEncoder = JSONEncoder(), decoder: JSONDecoder = JSONDecoder()) {
        self.suiteName = suiteName
        self.encoder = encoder
        self.decoder = decoder
    }

    private var defaults: UserDefaults {
        suiteName.flatMap(UserDefaults.init(suiteName:)) ?? .standard
    }

    public func getValue<Value: Decodable & Sendable>(_ type: Value.Type, forKey key: String) throws -> Value? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try decoder.decode(type, from: data)
    }

    public func setValue<Value: Encodable & Sendable>(_ value: Value, forKey key: String) throws {
        defaults.set(try encoder.encode(value), forKey: key)
    }

    public func removeValue(forKey key: String) {
        defaults.removeObject(forKey: key)
    }
}
