import Testing
@testable import DashboardFeature

struct MobileUsageRepositoryErrorMessageTests {
    private let errors = Environment().makeSut()

    @Test func everyErrorHasAMessageOfItsOwn() {
        let messages = errors.map(\.message)
        #expect(messages.allSatisfy { !$0.isEmpty })
        #expect(Set(messages).count == errors.count)
    }

    @Test func noMessageIsAnUntranslatedKey() {
        for message in errors.map(\.message) {
            #expect(!message.hasPrefix("error."), "untranslated: \(message)")
        }
    }
}

private struct Environment {
    /// Every error the repository can report.
    func makeSut() -> [MobileUsageRepositoryError] {
        [.offline, .server, .decoding]
    }
}
