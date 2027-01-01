import Foundation
import Localization

/// Turns the day a Subscription renews into the text of the renewal tile and the renewal detail screen.
struct MobileRenewalDetailModelMapper {
    private let now: @Sendable () -> Date
    private let locale: Locale
    private let calendar: Calendar

    /// - Parameter now: The clock, used for the countdown. It is read on every call.
    init(now: @escaping @Sendable () -> Date = { .now }, locale: Locale = .current, calendar: Calendar = .current) {
        self.now = now
        self.locale = locale
        self.calendar = calendar
    }

    func map(renewsAt: CalendarDay) -> MobileRenewalDetailModel {
        MobileRenewalDetailModel(
            dateText: dateText(renewsAt),
            countdownText: countdownText(for: renewsAt),
            infoText: localized("renewal.detail.info")
        )
    }

    /// The renewal countdown: "23 dagen", "1 dag", "Vandaag".
    private func countdownText(for renewsAt: CalendarDay) -> String {
        let days = renewsAt.days(from: now(), calendar: calendar)
        return days == 0 ? localized("renewal.today") : localized("renewal.days \(days)")
    }

    /// "20 januari 2027". Falls back to the ISO date if the day does not exist in the calendar.
    private func dateText(_ day: CalendarDay) -> String {
        guard let date = day.date(calendar: calendar) else { return day.isoString }
        return date.formatted(Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone).day().month(.wide).year())
    }
}
