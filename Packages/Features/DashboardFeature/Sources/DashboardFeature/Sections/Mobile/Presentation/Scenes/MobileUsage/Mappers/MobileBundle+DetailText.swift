import Foundation
import Localization

/// The text the detail screen of a Bundle shows. The two detail screens (SwiftUI and UIKit) share it.
extension MobileBundle {
    /// "1.500 MB" or "120 MIN", the same number the usage card shows.
    func totalText(locale: Locale = .current) -> String {
        usageText(used, unit: unit, locale: locale)
    }

    /// The usage per day, the most recent day first. Empty when the Bundle reports no usage per day.
    var dailyUsageMostRecentFirst: [MobileBundleDailyUsage] {
        // ISO dates are zero-padded, so sorting the strings sorts the days.
        dailyUsage.sorted { $0.day.isoString > $1.day.isoString }
    }
}

extension MobileBundleDailyUsage: Identifiable {
    /// The ISO date of the day, e.g. "2027-01-03".
    var id: String { day.isoString }

    /// "wo 3 jan".
    func dateText(locale: Locale = .current, calendar: Calendar = .current) -> String {
        guard let date = day.date(calendar: calendar) else { return day.isoString }
        return date.formatted(formatStyle(locale: locale, calendar: calendar).weekday(.abbreviated).day().month(.abbreviated))
    }

    /// "400 MB" or "45 MIN".
    func valueText(unit: MobileBundleUnit, locale: Locale = .current) -> String {
        usageText(used, unit: unit, locale: locale)
    }

    /// The spoken form, e.g. "woensdag 3 januari, 400 MB".
    func accessibilityText(unit: MobileBundleUnit, locale: Locale = .current, calendar: Calendar = .current) -> String {
        let value = valueText(unit: unit, locale: locale)
        guard let date = day.date(calendar: calendar) else { return "\(day.isoString), \(value)" }
        return "\(date.formatted(formatStyle(locale: locale, calendar: calendar).weekday(.wide).day().month(.wide))), \(value)"
    }

    private func formatStyle(locale: Locale, calendar: Calendar) -> Date.FormatStyle {
        Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
    }
}

private func usageText(_ used: Int, unit: MobileBundleUnit, locale: Locale) -> String {
    let unitText = switch unit {
    case .mb: localized("unit.mb")
    case .min: localized("unit.min")
    }
    return "\(used.formatted(.number.locale(locale))) \(unitText)"
}
