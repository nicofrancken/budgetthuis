import Foundation
import Testing
@testable import Localization

struct LocalizedTests {
    /// The test target has its own `Localizable.xcstrings`. Finding the key proves that the default
    /// `#bundle` resolved to the caller's bundle, not to the Localization package's own (which has none).
    @Test("Localized with default bundle returns text from callers bundle")
    func localizedWithDefaultBundleReturnsTextFromCallersBundle() {
        let text = localized("localization.test.greeting")
        #expect(["Hallo", "Hello"].contains(text))
    }

    @Test("Localized with interpolated count returns matching plural")
    func localizedWithInterpolatedCountReturnsMatchingPlural() {
        #expect(["1 dag", "1 day"].contains(localized("localization.test.days \(1)")))
        #expect(["3 dagen", "3 days"].contains(localized("localization.test.days \(3)")))
    }

    @Test("Localized when key is missing returns key")
    func localizedWhenKeyIsMissingReturnsKey() {
        #expect(localized("localization.test.missing") == "localization.test.missing")
    }

    @Test("Localized with explicit bundle returns text from that bundle")
    func localizedWithExplicitBundleReturnsTextFromThatBundle() {
        let text = localized("localization.test.greeting", bundle: .module)
        #expect(["Hallo", "Hello"].contains(text))
    }
}
