/// How full a Bundle is. Thresholds live here, in one place.
enum UsageLevel: Equatable {
    case normal
    case nearlyUsedUp
    case usedUp
    case unlimited

    static let nearlyUsedUpThreshold = 0.9
}
