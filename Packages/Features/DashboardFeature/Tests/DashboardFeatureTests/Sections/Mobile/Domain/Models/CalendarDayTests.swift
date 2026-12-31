import Foundation
import Testing
@testable import DashboardFeature

struct CalendarDayTests {
    private let environment = Environment()

    @Test func countsTheDaysFromNow() {
        let now = environment.now
        #expect(CalendarDay(year: 2027, month: 1, day: 20).days(from: now, calendar: environment.calendar) == 10)
        #expect(CalendarDay(year: 2027, month: 1, day: 11).days(from: now, calendar: environment.calendar) == 1)
        #expect(CalendarDay(year: 2027, month: 1, day: 10).days(from: now, calendar: environment.calendar) == 0)
    }

    @Test func aDayInThePastCountsAsZero() {
        #expect(CalendarDay(year: 2027, month: 1, day: 1).days(from: environment.now, calendar: environment.calendar) == 0)
    }
}

private struct Environment {
    /// 10 January 2027, one minute before midnight in Amsterdam.
    let calendar: Calendar
    let now: Date

    init() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        self.calendar = calendar
        now = calendar.date(from: DateComponents(year: 2027, month: 1, day: 10, hour: 23, minute: 59))!
    }
}
