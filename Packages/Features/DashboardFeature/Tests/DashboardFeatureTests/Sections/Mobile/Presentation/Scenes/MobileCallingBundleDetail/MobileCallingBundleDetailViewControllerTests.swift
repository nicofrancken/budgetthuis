import Foundation
import Testing
import UIKit
@testable import DashboardFeature

@MainActor
struct MobileCallingBundleDetailViewControllerTests {
    private let detail = MobileBundleDetailModelMapper(locale: Locale(identifier: "nl_NL")).map(
        makeBundle(.calling, used: 120, limit: nil, dailyUsage: [
            MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: 3), used: 45),
            MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: 4), used: 75),
        ])
    )

    @Test("Calling bundle detail with daily usage shows total and one row per day")
    func callingBundleDetailWithDailyUsageShowsTotalAndOneRowPerDay() {
        let texts = labels(in: Environment().makeSut(detail)).compactMap(\.text)
        #expect(texts.contains(detail.totalText))
        for day in detail.days {
            #expect(texts.contains(day.dateText))
            #expect(texts.contains(day.valueText))
        }
    }

    @Test("Calling bundle detail with daily usage lists days in model order")
    func callingBundleDetailWithDailyUsageListsDaysInModelOrder() {
        let values = labels(in: Environment().makeSut(detail)).compactMap(\.text).filter { detail.days.map(\.valueText).contains($0) }
        #expect(values == detail.days.map(\.valueText))
    }

    @Test("Calling bundle detail shows text without untranslated keys")
    func callingBundleDetailShowsTextWithoutUntranslatedKeys() {
        for text in labels(in: Environment().makeSut(detail)).compactMap(\.text) {
            #expect(!text.hasPrefix("detail."), "untranslated: \(text)")
        }
        let empty = MobileBundleDetailModel(totalText: "0 MIN", days: [])
        for text in labels(in: Environment().makeSut(empty)).compactMap(\.text) {
            #expect(!text.hasPrefix("detail."), "untranslated: \(text)")
        }
    }

    @Test("Calling bundle detail without daily usage shows empty message instead of list")
    func callingBundleDetailWithoutDailyUsageShowsEmptyMessageInsteadOfList() {
        let empty = MobileBundleDetailModel(totalText: "0 MIN", days: [])
        let texts = labels(in: Environment().makeSut(empty)).compactMap(\.text)
        #expect(texts.count == 2)
        #expect(!texts.contains("0 MIN"))
    }

    @Test("Calling bundle detail shows labels that follow dynamic type and wrap")
    func callingBundleDetailShowsLabelsThatFollowDynamicTypeAndWrap() {
        for label in labels(in: Environment().makeSut(detail)) {
            #expect(label.adjustsFontForContentSizeCategory)
            #expect(label.numberOfLines == 0)
        }
    }

    @Test("Calling bundle detail with daily usage exposes each row as one accessibility element")
    func callingBundleDetailWithDailyUsageExposesEachRowAsOneAccessibilityElement() {
        let spoken = accessibilityLabels(in: Environment().makeSut(detail).view)
        for day in detail.days {
            #expect(spoken.contains(day.accessibilityText))
        }
    }

    private func labels(in sut: UIViewController) -> [UILabel] {
        allSubviews(of: sut.view).compactMap { $0 as? UILabel }
    }

    private func allSubviews(of view: UIView) -> [UIView] {
        view.subviews.flatMap { [$0] + allSubviews(of: $0) }
    }

    private func accessibilityLabels(in view: UIView) -> [String] {
        allSubviews(of: view).filter(\.isAccessibilityElement).compactMap(\.accessibilityLabel)
    }
}

@MainActor
private struct Environment {
    func makeSut(_ detail: MobileBundleDetailModel) -> MobileCallingBundleDetailViewController {
        let sut = MobileCallingBundleDetailViewController(detail: detail, theme: .standard)
        sut.loadViewIfNeeded()
        sut.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        sut.view.layoutIfNeeded()
        return sut
    }
}
