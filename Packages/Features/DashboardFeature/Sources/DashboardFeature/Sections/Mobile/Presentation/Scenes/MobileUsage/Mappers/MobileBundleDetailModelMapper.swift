import Foundation
import Localization

/// Turns a Bundle into the text the detail screen shows.
struct MobileBundleDetailModelMapper {
    private let locale: Locale
    private let calendar: Calendar

    init(locale: Locale = .current, calendar: Calendar = .current) {
        self.locale = locale
        self.calendar = calendar
    }

    func map(_ bundle: MobileBundle) -> MobileBundleDetailModel {
        let unit = unitText(bundle.unit)
        let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
        // ISO dates are zero-padded, so sorting the strings sorts the days.
        let days: [MobileBundleDetailModel.Day] = bundle.dailyUsage
            .sorted { $0.day.isoString > $1.day.isoString }
            .compactMap { entry -> MobileBundleDetailModel.Day? in
                guard let date = entry.day.date(calendar: calendar) else { return nil }
                let value = valueText(entry.used, unit: unit)
                return MobileBundleDetailModel.Day(
                    id: entry.day.isoString,
                    dateText: date.formatted(style.weekday(.abbreviated).day().month(.abbreviated)),
                    valueText: value,
                    accessibilityText: "\(date.formatted(style.weekday(.wide).day().month(.wide))), \(value)"
                )
            }

        return MobileBundleDetailModel(totalText: valueText(bundle.used, unit: unit), days: days)
    }

    private func unitText(_ unit: MobileBundleUnit) -> String {
        switch unit {
        case .mb: localized("unit.mb")
        case .min: localized("unit.min")
        }
    }

    private func valueText(_ used: Int, unit: String) -> String {
        "\(used.formatted(.number.locale(locale))) \(unit)"
    }
}
