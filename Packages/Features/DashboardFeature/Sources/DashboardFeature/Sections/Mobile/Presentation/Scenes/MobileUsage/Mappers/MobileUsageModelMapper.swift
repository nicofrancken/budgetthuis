import Foundation
import DesignSystem
import Localization

/// Turns the domain data into what the Mobiel screen shows: formatted numbers, translated texts and card styles.
struct MobileUsageModelMapper {
    private let locale: Locale
    private let calendar: Calendar
    private let renewalMapper: MobileRenewalDetailModelMapper

    /// - Parameter now: The clock, used for the renewal countdown. It is read on every `map`.
    init(now: @escaping @Sendable () -> Date = { .now }, locale: Locale = .current, calendar: Calendar = .current) {
        self.locale = locale
        self.calendar = calendar
        renewalMapper = MobileRenewalDetailModelMapper(now: now, locale: locale, calendar: calendar)
    }

    /// - Parameters:
    ///   - data: Every Subscription of the Customer; they all appear in the picker.
    ///   - selected: The Selected Subscription, the only one that is mapped in full.
    func map(_ data: MobileUsageData, selected: MobileSubscription) -> MobileUsageOverviewModel {
        MobileUsageOverviewModel(
            choices: data.subscriptions.map { subscription in
                MobileUsageOverviewModel.Choice(id: subscription.id, phoneNumber: displayPhoneNumber(subscription.msisdn))
            },
            selected: MobileUsageOverviewModel.Subscription(
                id: selected.id,
                phoneNumber: displayPhoneNumber(selected.msisdn),
                sections: sections(for: selected),
                renewalText: renewalMapper.map(renewsAt: selected.renewsAt).countdownText
            )
        )
    }

    /// One section per Bundle type (data first), each showing the Subscription's Bundle of that type.
    private func sections(for subscription: MobileSubscription) -> [UsageSectionModel] {
        MobileBundleType.allCases.compactMap { bundleType in
            subscription.bundles.first { $0.bundleType == bundleType }.map(section(for:))
        }
    }

    private func section(for bundle: MobileBundle) -> UsageSectionModel {
        let used = bundle.used.formatted(.number.locale(locale))
        let unit = unitText(bundle.unit)
        let label = label(for: bundle)

        let value: String
        let summary: String
        
        if let limit = bundle.limit {
            let limitText = limit.formatted(.number.locale(locale))
            let percent = Int((bundle.progress * 100).rounded())
            value = localized("usage.value.limited \(used) \(limitText) \(unit)")
            summary = localized("usage.a11y.limited \(label) \(used) \(limitText) \(unit) \(percent)")
        } else {
            value = localized("usage.value.unlimited \(used) \(unit)")
            summary = localized("usage.a11y.unlimited \(label) \(used) \(unit)")
        }

        let status: String? = switch bundle.level {
        case .nearlyUsedUp: localized("usage.status.nearlyUsedUp")
        case .usedUp: localized("usage.status.usedUp")
        case .normal, .unlimited: nil
        }

        return UsageSectionModel(
            bundleType: bundle.bundleType,
            title: bundle.bundleType == .data ? localized("usage.card.data.title") : localized("usage.card.calling.title"),
            systemImage: bundle.bundleType == .data ? "cellularbars" : "phone.fill",
            label: label,
            value: value,
            progress: bundle.progress,
            style: bundle.barStyle,
            statusMessage: status,
            accessibilitySummary: status.map { "\(summary). \($0)" } ?? summary,
            bundleID: bundle.id
        )
    }

    private func label(for bundle: MobileBundle) -> String {
        switch (bundle.bundleType, bundle.isUnlimited) {
        case (.data, false): localized("usage.label.data.nl_eu")
        case (.data, true): localized("usage.label.data.unlimited.nl_eu")
        case (.calling, false): localized("usage.label.calling.limited")
        case (.calling, true): localized("usage.label.calling.unlimited")
        }
    }

    private func unitText(_ unit: MobileBundleUnit) -> String {
        switch unit {
        case .mb: localized("unit.mb")
        case .min: localized("unit.min")
        }
    }



    /// "0612345678" becomes "06 - 12 34 56 78". Anything else is shown as given.
    private func displayPhoneNumber(_ msisdn: String) -> String {
        let digits = msisdn.filter(\.isNumber)
        guard digits.count == 10, digits.hasPrefix("06") else { return msisdn }
        let rest = Array(digits.dropFirst(2))
        let pairs = stride(from: 0, to: rest.count, by: 2).map { String(rest[$0..<$0 + 2]) }
        return "06 - " + pairs.joined(separator: " ")
    }
}
