import Foundation
import Testing
@testable import DashboardFeature

struct MobileRenewalDetailModelMapperTests {
    private let renewsAt = CalendarDay(year: 2027, month: 1, day: 20)

    @Test func holdsTheDateTheCountdownAndTheInfo() {
        let detail = Environment().makeSut().map(renewsAt: renewsAt) // 10 January 2027, midday, Dutch
        #expect(detail.dateText == "20 januari 2027")
        #expect(detail.countdownText.contains("10"))
        #expect(!detail.infoText.isEmpty)
    }

    @Test func theCountdownMatchesTheTileOfTheOverview() {
        let env = Environment()
        #expect(env.makeSut().map(renewsAt: renewsAt).countdownText == env.tileText(renewsAt: renewsAt))
    }

    @Test func theDateFollowsTheLocale() {
        let detail = Environment(locale: Locale(identifier: "en_US")).makeSut().map(renewsAt: renewsAt)
        #expect(detail.dateText == "January 20, 2027")
    }

    @Test func noLocalizationKeyLeaksIntoTheUI() {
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
