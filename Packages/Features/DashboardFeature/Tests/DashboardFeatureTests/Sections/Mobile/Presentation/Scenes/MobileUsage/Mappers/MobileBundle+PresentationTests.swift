import DesignSystem
import Foundation
import Testing
@testable import DashboardFeature

struct MobileBundlePresentationTests {
    @Test("Level at each threshold returns matching level")
    func levelAtEachThresholdReturnsMatchingLevel() {
        #expect(Environment().makeSut(used: 1500, limit: 7000).level == .normal)
        #expect(Environment().makeSut(used: 6299, limit: 7000).level == .normal)
        #expect(Environment().makeSut(used: 6300, limit: 7000).level == .nearlyUsedUp) // exactly 90%
        #expect(Environment().makeSut(used: 6999, limit: 7000).level == .nearlyUsedUp)
        #expect(Environment().makeSut(used: 7000, limit: 7000).level == .usedUp)
        #expect(Environment().makeSut(used: 5, limit: nil).level == .unlimited)
    }

    @Test("Progress returns share of limit clamped to one and full when unlimited")
    func progressReturnsShareOfLimitClampedToOneAndFullWhenUnlimited() {
        #expect(Environment().makeSut(used: 1750, limit: 7000).progress == 0.25)
        #expect(Environment().makeSut(used: 9000, limit: 7000).progress == 1)
        #expect(Environment().makeSut(used: 0, limit: 7000).progress == 0)
        #expect(Environment().makeSut(used: 10, limit: nil).progress == 1)
    }

    @Test("Bar style for each bundle type and level returns matching style")
    func barStyleForEachBundleTypeAndLevelReturnsMatchingStyle() {
        #expect(Environment().makeSut(.data, used: 100, limit: 7000).barStyle == .green)
        #expect(Environment().makeSut(.calling, used: 100, limit: 300).barStyle == .blue)
        #expect(Environment().makeSut(.data, used: 100, limit: nil).barStyle == .greenGradient)
        #expect(Environment().makeSut(.calling, used: 100, limit: nil).barStyle == .blueGradient)
        #expect(Environment().makeSut(.data, used: 6500, limit: 7000).barStyle == .warning)
        #expect(Environment().makeSut(.calling, used: 300, limit: 300).barStyle == .warning)
    }
}

private struct Environment {
    /// The Bundle whose presentation is under test.
    func makeSut(_ bundleType: MobileBundleType = .data, used: Int, limit: Int?) -> MobileBundle {
        makeBundle(bundleType, used: used, limit: limit)
    }
}
