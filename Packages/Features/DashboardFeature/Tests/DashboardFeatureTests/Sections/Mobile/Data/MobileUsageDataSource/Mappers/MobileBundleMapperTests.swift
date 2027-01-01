import Foundation
import Testing
@testable import DashboardFeature

struct MobileBundleMapperTests {
    private let sut = Environment().makeSut()

    @Test("Map with known data bundle returns bundle")
    func mapWithKnownDataBundleReturnsBundle() {
        let bundle = sut.map(makeBundleDTO(id: "x", kind: "data", coverage: "nl_eu", unit: "MB", used: 10, limit: 20))
        #expect(bundle == MobileBundle(id: "x", bundleType: .data, coverage: .nlEU, unit: .mb, used: 10, limit: 20, dailyUsage: []))
    }

    @Test("Map with invalid daily usage dates returns only valid days")
    func mapWithInvalidDailyUsageDatesReturnsOnlyValidDays() {
        let bundle = sut.map(makeBundleDTO(used: 30, dailyUsage: [
            MobileBundleDailyUsageDTO(date: "2027-01-03", used: 10),
            MobileBundleDailyUsageDTO(date: "not a date", used: 5),
            MobileBundleDailyUsageDTO(date: "2027-01-04", used: 20),
        ]))
        #expect(bundle?.dailyUsage == [
            MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: 3), used: 10),
            MobileBundleDailyUsage(day: CalendarDay(year: 2027, month: 1, day: 4), used: 20),
        ])
    }

    @Test("Map when daily usage is missing returns no daily usage")
    func mapWhenDailyUsageIsMissingReturnsNoDailyUsage() {
        #expect(sut.map(makeBundleDTO(dailyUsage: nil))?.dailyUsage == [])
    }

    @Test("Map with known calling bundle returns unlimited calling bundle")
    func mapWithKnownCallingBundleReturnsUnlimitedCallingBundle() {
        let bundle = sut.map(makeBundleDTO(kind: "calling", unit: "MIN", used: 120, limit: nil))
        #expect(bundle?.bundleType == .calling)
        #expect(bundle?.unit == .min)
        #expect(bundle?.isUnlimited == true)
    }

    @Test("Map for each unknown kind coverage or unit returns nil", arguments: [
        ("roaming", "nl_eu", "MB"),
        ("data", "world", "MB"),
        ("data", "nl_eu", "GB"),
        ("", "nl_eu", "MB"),
        ("Data", "nl_eu", "MB"), // raw values are case-sensitive
    ])
    func mapForEachUnknownKindCoverageOrUnitReturnsNil(kind: String, coverage: String, unit: String) {
        #expect(sut.map(makeBundleDTO(kind: kind, coverage: coverage, unit: unit)) == nil)
    }
}

private struct Environment {
    func makeSut() -> MobileBundleMapper {
        MobileBundleMapper()
    }
}
