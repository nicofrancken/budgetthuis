import Foundation

/// A key-value store for small `Codable` values that must survive a relaunch.
///
/// The calls are synchronous: the values are small and the store is local, so a call returns at once. A backend that can be
/// slow, such as a file, a database or the Keychain, would get a protocol of its own.
///
/// Callers depend on this protocol and never on where the values are kept, so tests can inject a generated mock.
///
/// sourcery: AutoMockable
public protocol PersistentStorage: Sendable {
    /// The value stored under `key`, or `nil` when there is none.
    /// - Throws: A `DecodingError` when the stored data is not a `Value`.
    func getValue<Value: Decodable & Sendable>(_ type: Value.Type, forKey key: String) throws -> Value?

    /// Stores `value` under `key`, replacing what was there.
    /// - Throws: An `EncodingError` when `value` cannot be encoded. Nothing is stored then.
    func setValue<Value: Encodable & Sendable>(_ value: Value, forKey key: String) throws

    /// Forgets the value stored under `key`. Does nothing when there is none.
    func removeValue(forKey key: String)
}
