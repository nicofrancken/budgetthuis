import Foundation
import Testing
@testable import DashboardFeature

struct UserDefaultsMobileSubscriptionSelectionDataSourceTests {
    private static let key = "mobileUsage.selectedSubscriptionID"

    @Test("Load selected subscription ID when nothing is stored returns nil")
    func loadSelectedSubscriptionIDWhenNothingIsStoredReturnsNil() {
        let sut = Environment().makeSut()
        #expect(sut.loadSelectedSubscriptionID() == nil)
    }

    @Test("Load selected subscription ID returns stored ID")
    func loadSelectedSubscriptionIDReturnsStoredID() {
        let sut = Environment(stored: "b").makeSut()
        #expect(sut.loadSelectedSubscriptionID() == "b")
    }

    @Test("Load selected subscription ID reads only its own key")
    func loadSelectedSubscriptionIDReadsOnlyItsOwnKey() {
        let env = Environment()
        _ = env.makeSut().loadSelectedSubscriptionID()
        #expect(env.storage.getValueReceivedInvocations.map(\.key) == [Self.key])
    }

    @Test("Save selected subscription ID with ID writes only its own key")
    func saveSelectedSubscriptionIDWithIDWritesOnlyItsOwnKey() {
        let env = Environment()
        env.makeSut().saveSelectedSubscriptionID("b")
        #expect(env.storage.setValueReceivedInvocations.map(\.key) == [Self.key])
        #expect(env.storage.setValueReceivedInvocations.map { $0.value as? String } == ["b"])
        #expect(env.storage.removeValueCallsCount == 0)
    }

    @Test("Save selected subscription ID with nil removes its key and writes nothing")
    func saveSelectedSubscriptionIDWithNilRemovesItsKeyAndWritesNothing() {
        let env = Environment()
        env.makeSut().saveSelectedSubscriptionID(nil)
        #expect(env.storage.removeValueReceivedInvocations == [Self.key])
        #expect(env.storage.setValueCallsCount == 0)
    }

    @Test("Load selected subscription ID when storage cannot be read returns nil")
    func loadSelectedSubscriptionIDWhenStorageCannotBeReadReturnsNil() {
        let sut = Environment(stored: "b", isBroken: true).makeSut()
        #expect(sut.loadSelectedSubscriptionID() == nil)
    }

    @Test("Save selected subscription ID when storage cannot be written ignores error")
    func saveSelectedSubscriptionIDWhenStorageCannotBeWrittenIgnoresError() {
        let env = Environment(isBroken: true)
        env.makeSut().saveSelectedSubscriptionID("b")
        #expect(env.storage.setValueCallsCount == 1)
    }
}

private struct Environment {
    struct BrokenStorage: Error {}

    let storage = PersistentStorageMock()

    /// - Parameters:
    ///   - stored: What the storage holds under any key.
    ///   - isBroken: Every read and write throws, like a storage that cannot be reached.
    init(stored: String? = nil, isBroken: Bool = false) {
        storage.getValueReturnValue = stored
        if isBroken {
            storage.getValueThrowableError = BrokenStorage()
            storage.setValueThrowableError = BrokenStorage()
        }
    }

    func makeSut() -> UserDefaultsMobileSubscriptionSelectionDataSource {
        UserDefaultsMobileSubscriptionSelectionDataSource(storage: storage)
    }
}
