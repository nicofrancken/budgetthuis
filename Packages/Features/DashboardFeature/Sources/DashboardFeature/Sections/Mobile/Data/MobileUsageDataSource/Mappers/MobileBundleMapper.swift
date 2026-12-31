import Foundation

struct MobileBundleMapper {
    /// `nil` when the app does not know the Bundle's type, coverage or unit (see ADR 0001).
    func map(_ dto: MobileBundleDTO) -> MobileBundle? {
        guard
            let bundleType = MobileBundleType(rawValue: dto.kind),
            let coverage = MobileBundleCoverage(rawValue: dto.coverage),
            let unit = MobileBundleUnit(rawValue: dto.unit)
        else { return nil }

        let dailyUsage = (dto.dailyUsage ?? []).compactMap { entry in
            CalendarDay(isoString: entry.date).map { MobileBundleDailyUsage(day: $0, used: entry.used) }
        }

        return MobileBundle(id: dto.id, bundleType: bundleType, coverage: coverage, unit: unit, used: dto.used, limit: dto.limit, dailyUsage: dailyUsage)
    }
}
