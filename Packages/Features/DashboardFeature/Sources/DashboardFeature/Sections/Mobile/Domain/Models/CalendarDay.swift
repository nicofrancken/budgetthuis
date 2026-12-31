import Foundation

/// A date without a time, like "2027-01-20". Day arithmetic happens in the device's calendar.
struct CalendarDay: Hashable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// Parses "yyyy-MM-dd".
    init?(isoString: String) {
        let parts = isoString.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    var isoString: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// The start of this day in `calendar`.
    func date(calendar: Calendar = .current) -> Date? {
        calendar.date(from: DateComponents(year: year, month: month, day: day))
    }

    /// Whole calendar days from `now` until this day, never negative.
    func days(from now: Date, calendar: Calendar = .current) -> Int {
        guard let target = calendar.date(from: DateComponents(year: year, month: month, day: day)) else { return 0 }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: target)).day ?? 0
        return max(days, 0)
    }
}
