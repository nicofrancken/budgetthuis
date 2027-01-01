import Testing
@testable import DashboardFeature

struct MobileUsageRepositoryErrorMessageTests {
    private let errors = Environment().makeSut()

    @Test("Message for each error returns distinct non empty message")
    func messageForEachErrorReturnsDistinctNonEmptyMessage() {
        let messages = errors.map(\.message)
        #expect(messages.allSatisfy { !$0.isEmpty })
        #expect(Set(messages).count == errors.count)
    }

    @Test("Message for each error returns translated text")
    func messageForEachErrorReturnsTranslatedText() {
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
