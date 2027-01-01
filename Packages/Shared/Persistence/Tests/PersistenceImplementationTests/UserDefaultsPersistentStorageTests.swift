import Foundation
import Testing
import PersistenceInterface
@testable import PersistenceImplementation

struct UserDefaultsPersistentStorageTests {
    private struct Profile: Codable, Equatable, Sendable {
        let name: String
        let age: Int
    }

    @Test("Get value when nothing is stored returns nil")
    func getValueWhenNothingIsStoredReturnsNil() throws {
        let sut = Environment().makeSut()
        #expect(try sut.getValue(String.self, forKey: "k") == nil)
    }

    @Test("Get value after set value with string returns string")
    func getValueAfterSetValueWithStringReturnsString() throws {
        let sut = Environment().makeSut()
        try sut.setValue("b", forKey: "k")
        #expect(try sut.getValue(String.self, forKey: "k") == "b")
    }

    @Test("Get value after set value with codable struct returns struct")
    func getValueAfterSetValueWithCodableStructReturnsStruct() throws {
        let sut = Environment().makeSut()
        try sut.setValue(Profile(name: "Sam", age: 41), forKey: "k")
        #expect(try sut.getValue(Profile.self, forKey: "k") == Profile(name: "Sam", age: 41))
    }

    @Test("Set value with existing key replaces value")
    func setValueWithExistingKeyReplacesValue() throws {
        let sut = Environment().makeSut()
        try sut.setValue(1, forKey: "k")
        try sut.setValue(2, forKey: "k")
        #expect(try sut.getValue(Int.self, forKey: "k") == 2)
    }

    @Test("Get value with different keys returns each keys own value")
    func getValueWithDifferentKeysReturnsEachKeysOwnValue() throws {
        let sut = Environment().makeSut()
        try sut.setValue("a", forKey: "one")
        try sut.setValue("b", forKey: "two")
        #expect(try sut.getValue(String.self, forKey: "one") == "a")
        #expect(try sut.getValue(String.self, forKey: "two") == "b")
    }

    @Test("Remove value with stored value makes get value return nil")
    func removeValueWithStoredValueMakesGetValueReturnNil() throws {
        let sut = Environment().makeSut()
        try sut.setValue("b", forKey: "k")
        sut.removeValue(forKey: "k")
        #expect(try sut.getValue(String.self, forKey: "k") == nil)
    }

    @Test("Remove value when value is missing does nothing")
    func removeValueWhenValueIsMissingDoesNothing() throws {
        let sut = Environment().makeSut()
        sut.removeValue(forKey: "missing")
        #expect(try sut.getValue(String.self, forKey: "missing") == nil)
    }

    @Test("Get value with new storage on same defaults returns stored value")
    func getValueWithNewStorageOnSameDefaultsReturnsStoredValue() throws {
        let env = Environment()
        try env.makeSut().setValue("b", forKey: "k")
        #expect(try env.makeSut().getValue(String.self, forKey: "k") == "b")
    }

    @Test("Get value with value of other type throws decoding error")
    func getValueWithValueOfOtherTypeThrowsDecodingError() throws {
        let sut = Environment().makeSut()
        try sut.setValue("text", forKey: "k")
        #expect(throws: DecodingError.self) {
            try sut.getValue(Profile.self, forKey: "k")
        }
    }

    @Test("Set value when encoding fails throws encoding error and keeps old value")
    func setValueWhenEncodingFailsThrowsEncodingErrorAndKeepsOldValue() throws {
        struct Unencodable: Encodable, Sendable {
            func encode(to encoder: Encoder) throws { throw EncodingError.invalidValue(0, .init(codingPath: [], debugDescription: "no")) }
        }
        let sut = Environment().makeSut()
        try sut.setValue("old", forKey: "k")
        #expect(throws: EncodingError.self) {
            try sut.setValue(Unencodable(), forKey: "k")
        }
        #expect(try sut.getValue(String.self, forKey: "k") == "old")
    }

    @Test("Get value through persistent storage protocol returns stored value")
    func getValueThroughPersistentStorageProtocolReturnsStoredValue() throws {
        let storage: any PersistentStorage = Environment().makeSut()
        try storage.setValue(7, forKey: "k")
        #expect(try storage.getValue(Int.self, forKey: "k") == 7)
    }
}

private struct Environment {
    /// A fresh, empty suite per test.
    let suiteName = UUID().uuidString

    func makeSut() -> UserDefaultsPersistentStorage {
        UserDefaultsPersistentStorage(suiteName: suiteName)
    }
}
