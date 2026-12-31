import Foundation
import Testing
import PersistenceInterface
@testable import PersistenceImplementation

struct UserDefaultsPersistentStorageTests {
    private struct Profile: Codable, Equatable, Sendable {
        let name: String
        let age: Int
    }

    @Test func hasNoValueInitially() throws {
        let sut = Environment().makeSut()
        #expect(try sut.getValue(String.self, forKey: "k") == nil)
    }

    @Test func remembersAString() throws {
        let sut = Environment().makeSut()
        try sut.setValue("b", forKey: "k")
        #expect(try sut.getValue(String.self, forKey: "k") == "b")
    }

    @Test func remembersACodableStruct() throws {
        let sut = Environment().makeSut()
        try sut.setValue(Profile(name: "Sam", age: 41), forKey: "k")
        #expect(try sut.getValue(Profile.self, forKey: "k") == Profile(name: "Sam", age: 41))
    }

    @Test func settingAgainReplacesTheValue() throws {
        let sut = Environment().makeSut()
        try sut.setValue(1, forKey: "k")
        try sut.setValue(2, forKey: "k")
        #expect(try sut.getValue(Int.self, forKey: "k") == 2)
    }

    @Test func keysAreIndependent() throws {
        let sut = Environment().makeSut()
        try sut.setValue("a", forKey: "one")
        try sut.setValue("b", forKey: "two")
        #expect(try sut.getValue(String.self, forKey: "one") == "a")
        #expect(try sut.getValue(String.self, forKey: "two") == "b")
    }

    @Test func removingAValueForgetsIt() throws {
        let sut = Environment().makeSut()
        try sut.setValue("b", forKey: "k")
        sut.removeValue(forKey: "k")
        #expect(try sut.getValue(String.self, forKey: "k") == nil)
    }

    @Test func removingAMissingValueDoesNothing() throws {
        let sut = Environment().makeSut()
        sut.removeValue(forKey: "missing")
        #expect(try sut.getValue(String.self, forKey: "missing") == nil)
    }

    @Test func theValueSurvivesANewStorageOnTheSameDefaults() throws {
        let env = Environment()
        try env.makeSut().setValue("b", forKey: "k")
        #expect(try env.makeSut().getValue(String.self, forKey: "k") == "b")
    }

    @Test func aValueOfAnotherTypeIsADecodingError() throws {
        let sut = Environment().makeSut()
        try sut.setValue("text", forKey: "k")
        #expect(throws: DecodingError.self) {
            try sut.getValue(Profile.self, forKey: "k")
        }
    }

    @Test func aFailedEncodingStoresNothing() throws {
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

    @Test func worksThroughTheProtocol() throws {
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
