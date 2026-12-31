@testable import DashboardFeature

/// Collects what the view model sends to its output closure.
@MainActor
final class OutputRecorder {
    private(set) var outputs: [MobileUsageOutput] = []

    func record(_ output: MobileUsageOutput) {
        outputs.append(output)
    }
}

extension MobileUsageOutput: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case let (.onBundleSelected(a), .onBundleSelected(b)): a == b
        case let (.onRenewalSelected(a), .onRenewalSelected(b)): a == b
        default: false
        }
    }
}
