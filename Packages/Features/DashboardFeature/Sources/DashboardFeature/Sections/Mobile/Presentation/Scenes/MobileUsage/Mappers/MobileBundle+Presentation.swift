import DesignSystem

extension MobileBundle {
    /// Used / limit, clamped to 0...1. Unlimited Bundles report 1 (their bar is a full gradient).
    var progress: Double {
        guard let limit else { return 1 }
        guard limit > 0 else { return 1 }
        return min(max(Double(used) / Double(limit), 0), 1)
    }

    var level: UsageLevel {
        guard limit != nil else { return .unlimited }
        if progress >= 1 { return .usedUp }
        if progress >= UsageLevel.nearlyUsedUpThreshold { return .nearlyUsedUp }
        return .normal
    }

    var barStyle: UsageProgressStyle {
        switch level {
        case .unlimited: bundleType == .data ? .greenGradient : .blueGradient
        case .nearlyUsedUp, .usedUp: .warning
        case .normal: bundleType == .data ? .green : .blue
        }
    }
}
