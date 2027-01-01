import Foundation
import Testing
@testable import DashboardFeature

struct MobileRenewalDetailModelMapperTests {
    private let renewsAt = CalendarDay(year: 2027, month: 1, day: 20)

    @Test("Map with renewal day returns date countdown and info")
    func mapWithRenewalDayReturnsDateCountdownAndInfo() {
        let detail = Environment().makeSut().map(renewsAt: renewsAt) // 10 January 2027, midday, Dutch
        #expect(detail.dateText == "20 januari 2027")
        #expect(detail.countdownText.contains("10"))
        #expect(!detail.infoText.isEmpty)
    }

    @Test("Map with renewal day returns countdown that matches overview tile")
    func mapWithRenewalDayReturnsCountdownThatMatchesOverviewTile() {
        let env = Environment()
        #expect(env.makeSut().map(renewsAt: renewsAt).countdownText == env.tileText(renewsAt: renewsAt))
    }

    @Test("Map with english locale returns english date")
    func mapWithEnglishLocaleReturnsEnglishDate() {
        let detail = Environment(locale: Locale(identifier: "en_US")).makeSut().map(renewsAt: renewsAt)
        #expect(detail.dateText == "January 20, 2027")
    }

    @Test("Map returns text without untranslated keys")
    func mapReturnsTextWithoutUntranslatedKeys() {
        let sut = Environment().makeSut()
        for day in [10, 11, 33] {
            let detail = sut.map(renewsAt: CalendarDay(year: 2027, month: 1, day: day))
            for text in [detail.dateText, detail.countdownText, detail.infoText] {
                #expect(!text.contains("renewal."), "untranslated: \(text)")
                #expect(!text.contains("%"), "unformatted: \(text)")
            }
        }
    }
}

private struct Environment {
    let locale: Locale
    let calendar: Calendar
    let now: Date

    /// 10 January 2027, midday, in Amsterdam.
    init(locale: Locale = Locale(identifier: "nl_NL")) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        self.locale = locale
        self.calendar = calendar
        now = calendar.date(from: DateComponents(year: 2027, month: 1, day: 10, hour: 12))!
    }

    func makeSut() -> MobileRenewalDetailModelMapper {
        let now = now
        return MobileRenewalDetailModelMapper(now: { now }, locale: locale, calendar: calendar)
    }

    /// What the overview's renewal tile says for the same day.
    func tileText(renewsAt: CalendarDay) -> String {
        let now = now
        let subscription = makeSubscription(renewsAt: renewsAt)
        return MobileUsageModelMapper(now: { now }, locale: locale, calendar: calendar)
            .map(MobileUsageData(subscriptions: [subscription]), selected: subscription).selected.renewalText
    }
}
