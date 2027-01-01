import Foundation
import Testing
@testable import DashboardFeature

struct MobileUsageModelMapperTests {
    @Test("Map with nearly used up or used up bundle returns distinct status messages")
    func mapWithNearlyUsedUpOrUsedUpBundleReturnsDistinctStatusMessages() {
        let env = Environment()
        let nearly = env.sections([makeBundle(used: 6500, limit: 7000)])[0]
        let used = env.sections([makeBundle(used: 7000, limit: 7000)])[0]
        let normal = env.sections([makeBundle(used: 1500, limit: 7000)])[0]
        let unlimited = env.sections([makeBundle(used: 1500, limit: nil)])[0]
        #expect(nearly.statusMessage != nil)
        #expect(used.statusMessage != nil)
        #expect(nearly.statusMessage != used.statusMessage)
        #expect(normal.statusMessage == nil)
        #expect(unlimited.statusMessage == nil)
    }

    @Test("Map for each locale returns megabyte values in that locale")
    func mapForEachLocaleReturnsMegabyteValuesInThatLocale() {
        let bundles = [makeBundle(used: 1500, limit: 7000)]
        let dutch = Environment(locale: Locale(identifier: "nl_NL")).sections(bundles)[0]
        let english = Environment(locale: Locale(identifier: "en_US")).sections(bundles)[0]
        #expect(dutch.value.contains("1.500"))
        #expect(dutch.value.contains("7.000"))
        #expect(english.value.contains("1,500"))
        #expect(english.value.contains("7,000"))
        #expect(!english.value.contains("GB"))
        #expect(english.value.contains("MB"))
    }

    @Test("Map with unlimited bundle returns value with infinity and usage")
    func mapWithUnlimitedBundleReturnsValueWithInfinityAndUsage() {
        let section = Environment().sections([makeBundle(.calling, used: 120, limit: nil)])[0]
        #expect(section.value.contains("∞"))
        #expect(section.value.contains("120"))
    }

    @Test("Map returns text without untranslated keys")
    func mapReturnsTextWithoutUntranslatedKeys() {
        let env = Environment()
        let bundles = [
            makeBundle(.data, used: 6500, limit: 7000),
            makeBundle(.data, used: 5, limit: nil),
            makeBundle(.calling, used: 300, limit: 300),
            makeBundle(.calling, used: 5, limit: nil),
        ]
        let renewals = [10, 11, 33].map { day in
            makeSubscription(renewsAt: CalendarDay(year: 2027, month: 1, day: day))
        }
        let sectionTexts = env.sections(bundles).flatMap { section in
            [section.title, section.label, section.value, section.statusMessage ?? "", section.accessibilitySummary]
        }
        let renewalTexts = renewals.map { env.overview([$0]).selected.renewalText }
        for text in sectionTexts + renewalTexts {
            #expect(!text.contains("usage."), "untranslated: \(text)")
            #expect(!text.contains("renewal."), "untranslated: \(text)")
            #expect(!text.contains("%"), "unformatted: \(text)")
        }
    }

    @Test("Map with renewal day returns renewal text counting days from now")
    func mapWithRenewalDayReturnsRenewalTextCountingDaysFromNow() {
        let env = Environment() // 10 January 2027, midday
        let texts = [10, 11, 20].map { day in
            env.overview([makeSubscription(renewsAt: CalendarDay(year: 2027, month: 1, day: day))]).selected.renewalText
        }
        #expect(Set(texts).count == 3) // today, 1 day, 10 days
        #expect(texts[2].contains("10"))
    }

    @Test("Map returns cards with ID of their bundle")
    func mapReturnsCardsWithIDOfTheirBundle() {
        let data = makeBundle(.data, used: 500, limit: 7000)
        let calling = makeBundle(.calling, used: 45, limit: nil)
        #expect(Environment().sections([data, calling]).map(\.bundleID) == [data.id, calling.id])
    }

    @Test("Map with mixed bundles returns sections per bundle type with data first")
    func mapWithMixedBundlesReturnsSectionsPerBundleTypeWithDataFirst() {
        let sections = Environment().sections([
            makeBundle(.calling, used: 1, limit: 2),
            makeBundle(.data, used: 1, limit: 2),
            makeBundle(.data, used: 2, limit: 2),
        ])
        #expect(sections.map(\.bundleType) == [.data, .calling])
        #expect(sections.count == 2)
    }

    @Test("Map with selected subscription returns overview of only that subscription")
    func mapWithSelectedSubscriptionReturnsOverviewOfOnlyThatSubscription() {
        let subscriptions = [
            makeSubscription(id: "a", bundles: [makeBundle(.calling, used: 1, limit: 2), makeBundle(.data, used: 1, limit: 2)]),
            makeSubscription(id: "b"),
        ]

        let first = Environment().overview(subscriptions, selecting: 0)
        #expect(first.selected.id == "a")
        #expect(first.selected.sections.map(\.bundleType) == [.data, .calling])
        #expect(!first.selected.renewalText.isEmpty)

        let second = Environment().overview(subscriptions, selecting: 1)
        #expect(second.selected.id == "b")
        #expect(second.selected.sections.map(\.bundleType) == [.data])
    }

    @Test("Map for each selected subscription returns choices for every subscription")
    func mapForEachSelectedSubscriptionReturnsChoicesForEverySubscription() {
        let subscriptions = [makeSubscription(id: "a"), makeSubscription(id: "b"), makeSubscription(id: "c")]

        for index in subscriptions.indices {
            let overview = Environment().overview(subscriptions, selecting: index)
            #expect(overview.choices.map(\.id) == ["a", "b", "c"])
            #expect(overview.choices.map(\.phoneNumber) == Array(repeating: "06 - 12 34 56 78", count: 3))
        }
    }

    @Test("Map with phone number formats dutch numbers and keeps international numbers")
    func mapWithPhoneNumberFormatsDutchNumbersAndKeepsInternationalNumbers() {
        let env = Environment()
        #expect(env.phoneNumber("0612345678") == "06 - 12 34 56 78")
        #expect(env.phoneNumber("+31612345678") == "+31612345678")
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

    func makeSut() -> MobileUsageModelMapper {
        let now = now
        return MobileUsageModelMapper(now: { now }, locale: locale, calendar: calendar)
    }

    /// The overview of these Subscriptions, with the one at `index` selected.
    func overview(_ subscriptions: [MobileSubscription], selecting index: Int = 0) -> MobileUsageOverviewModel {
        makeSut().map(MobileUsageData(subscriptions: subscriptions), selected: subscriptions[index])
    }

    /// The cards of one Subscription that has these Bundles.
    func sections(_ bundles: [MobileBundle]) -> [UsageSectionModel] {
        overview([makeSubscription(bundles: bundles)]).selected.sections
    }

    func phoneNumber(_ msisdn: String) -> String {
        var subscription = makeSubscription()
        subscription = MobileSubscription(id: subscription.id, msisdn: msisdn, renewsAt: subscription.renewsAt, bundles: subscription.bundles)
        return overview([subscription]).selected.phoneNumber
    }
}
