import Foundation
import Testing
@testable import DashboardFeature

struct MobileBundleDetailTextTests {
    @Test("Daily usage most recent first returns most recent day first")
    func dailyUsageMostRecentFirstReturnsMostRecentDayFirst() {
        let sut = Environment().makeSut(used: 1500, dailyUsage: [usage(3, 500), usage(5, 250), usage(4, 750)])
        #expect(sut.dailyUsageMostRecentFirst.map(\.id) == ["2027-01-05", "2027-01-04", "2027-01-03"])
    }

    @Test("Daily usage most recent first when daily usage is missing returns no days")
    func dailyUsageMostRecentFirstWhenDailyUsageIsMissingReturnsNoDays() {
        let sut = Environment().makeSut(used: 1500, dailyUsage: [])
        #expect(sut.dailyUsageMostRecentFirst.isEmpty)
    }

    @Test("Total text returns usage with unit")
    func totalTextReturnsUsageWithUnit() {
        let env = Environment()
        #expect(env.makeSut(used: 1500).totalText(locale: env.locale) == "1.500 MB")
    }

    @Test("Total text with calling bundle returns usage in minutes")
    func totalTextWithCallingBundleReturnsUsageInMinutes() {
        let env = Environment()
        #expect(env.makeSut(.calling, used: 120).totalText(locale: env.locale) == "120 MIN")
    }

    @Test("Total text with daily usage returns total that equals sum of days")
    func totalTextWithDailyUsageReturnsTotalThatEqualsSumOfDays() {
        let env = Environment()
        let sut = env.makeSut(used: 1500, dailyUsage: [usage(3, 500), usage(4, 750), usage(5, 250)])
        #expect(sut.dailyUsage.map(\.used).reduce(0, +) == sut.used)
        #expect(sut.totalText(locale: env.locale) == "1.500 MB")
    }

    @Test("Value text for each day returns usage with unit")
    func valueTextForEachDayReturnsUsageWithUnit() {
        let env = Environment()
        let sut = env.makeSut(used: 1500, dailyUsage: [usage(3, 500), usage(5, 250), usage(4, 750)])
        #expect(sut.dailyUsageMostRecentFirst.map { $0.valueText(unit: sut.unit, locale: env.locale) } == ["250 MB", "750 MB", "500 MB"])
    }

    @Test("Value text with calling bundle returns usage in minutes")
    func valueTextWithCallingBundleReturnsUsageInMinutes() {
        let env = Environment()
        let sut = env.makeSut(.calling, used: 120, dailyUsage: [usage(3, 45), usage(4, 75)])
        #expect(sut.dailyUsageMostRecentFirst.map { $0.valueText(unit: sut.unit, locale: env.locale) } == ["75 MIN", "45 MIN"])
    }

    @Test("Date text for each locale returns date in that locale")
    func dateTextForEachLocaleReturnsDateInThatLocale() {
        let dutch = Environment()
        let english = Environment(locale: Locale(identifier: "en_US"))
        let day = usage(3, 500)
        #expect(day.dateText(locale: dutch.locale, calendar: dutch.calendar).contains("jan"))
        #expect(day.dateText(locale: english.locale, calendar: english.calendar).contains("Jan"))
    }

    @Test("Accessibility text returns spoken date and value")
    func accessibilityTextReturnsSpokenDateAndValue() {
        let env = Environment()
        let text = usage(3, 500).accessibilityText(unit: .mb, locale: env.locale, calendar: env.calendar)
        #expect(text.contains("januari"))
        #expect(text.hasSuffix("500 MB"))
    }
}

private struct Environment {
    let locale: Locale

    init(locale: Locale = Locale(identifier: "nl_NL")) {
        self.locale = locale
    }

    var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        return calendar
    }

    /// A Bundle with this usage per day.
    func makeSut(_ bundleType: MobileBundleType = .data, used: Int, dailyUsage: [MobileBundleDailyUsage] = []) -> MobileBundle {
        makeBundle(bundleType, used: used, limit: nil, dailyUsage: dailyUsage)
    }
}

/// The usage of one day in January 2027.
private func usage(_ day: Int, _ used: Int) -> MobileBundleDailyUsage {
    MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: day), used: used)
}
