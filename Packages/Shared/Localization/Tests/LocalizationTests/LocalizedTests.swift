import Foundation
import Testing
@testable import Localization

struct LocalizedTests {
    /// The test target has its own `Localizable.xcstrings`. Finding the key proves that the default
    /// `#bundle` resolved to the caller's bundle, not to the Localization package's own (which has none).
    @Test func resolvesAgainstTheCallersBundle() {
        let text = localized("localization.test.greeting")
        #expect(["Hallo", "Hello"].contains(text))
    }

    @Test func interpolationsAndPluralsWork() {
        #expect(["1 dag", "1 day"].contains(localized("localization.test.days \(1)")))
        #expect(["3 dagen", "3 days"].contains(localized("localization.test.days \(3)")))
    }

    @Test func aMissingKeyFallsBackToTheKey() {
        #expect(localized("localization.test.missing") == "localization.test.missing")
    }

    @Test func aBundleCanBePassedExplicitly() {
        let text = localized("localization.test.greeting", bundle: .module)
        #expect(["Hallo", "Hello"].contains(text))
    }
}
