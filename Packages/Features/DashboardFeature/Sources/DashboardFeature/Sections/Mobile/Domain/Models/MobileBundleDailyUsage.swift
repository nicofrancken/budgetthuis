import Foundation

/// The part of a Bundle's usage that happened on one day.
struct MobileBundleDailyUsage: Hashable, Sendable {
    let day: CalendarDay
    let used: Int

    init(day: CalendarDay, used: Int) {
        self.day = day
        self.used = used
    }
}
