import Foundation
import Testing
@testable import DashboardFeature

struct MobileBundleDetailModelMapperTests {
    private let mapper = Environment().makeSut()

    @Test("Map with daily usage returns most recent day first and total")
    func mapWithDailyUsageReturnsMostRecentDayFirstAndTotal() throws {
        let bundle = makeBundle(used: 1500, limit: 7000, dailyUsage: [
            usage(3, 500), usage(5, 250), usage(4, 750),
        ])
        let model = mapper.map(bundle)
        #expect(model.days.map(\.id) == ["2027-01-05", "2027-01-04", "2027-01-03"])
        #expect(model.totalText == "1.500 MB")
        #expect(model.days.map(\.valueText) == ["250 MB", "750 MB", "500 MB"])
    }

    @Test("Map with daily usage returns total that equals sum of days")
    func mapWithDailyUsageReturnsTotalThatEqualsSumOfDays() throws {
        let bundle = makeBundle(used: 1500, limit: nil, dailyUsage: [usage(3, 500), usage(4, 750), usage(5, 250)])
        #expect(bundle.dailyUsage.map(\.used).reduce(0, +) == bundle.used)
        #expect(mapper.map(bundle).totalText == "1.500 MB")
    }

    @Test("Map for each locale returns dates in that locale")
    func mapForEachLocaleReturnsDatesInThatLocale() throws {
        let bundle = makeBundle(used: 500, limit: 7000, dailyUsage: [usage(3, 500)])
        let dutch = mapper.map(bundle).days[0]
        let english = Environment(locale: Locale(identifier: "en_US")).makeSut().map(bundle).days[0]
        #expect(dutch.dateText.contains("jan"))
        #expect(english.dateText.contains("Jan"))
        #expect(dutch.accessibilityText.contains("januari"))
        #expect(dutch.accessibilityText.hasSuffix("500 MB"))
    }

    @Test("Map when daily usage is missing returns no days and total")
    func mapWhenDailyUsageIsMissingReturnsNoDaysAndTotal() {
        let model = mapper.map(makeBundle(used: 1500, limit: 7000))
        #expect(model.days.isEmpty)
        #expect(model.totalText == "1.500 MB")
    }

    @Test("Map with calling bundle returns values in minutes")
    func mapWithCallingBundleReturnsValuesInMinutes() {
        let model = mapper.map(makeBundle(.calling, used: 120, limit: nil, dailyUsage: [usage(3, 45), usage(4, 75)]))
        #expect(model.totalText == "120 MIN")
        #expect(model.days.map(\.valueText) == ["75 MIN", "45 MIN"])
    }
}

private struct Environment {
    let locale: Locale

    init(locale: Locale = Locale(identifier: "nl_NL")) {
        self.locale = locale
    }

    func makeSut() -> MobileBundleDetailModelMapper {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        return MobileBundleDetailModelMapper(locale: locale, calendar: calendar)
    }
}

/// The usage of one day in January 2027.
private func usage(_ day: Int, _ used: Int) -> MobileBundleDailyUsage {
    MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: day), used: used)
}
