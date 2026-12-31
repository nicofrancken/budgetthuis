import Foundation

/// A canned server behaviour, selectable with the `-mockScenario <name>` launch argument.
public enum MockScenario: String, CaseIterable, Sendable {
    case normal
    case nearLimit
    case unlimited
    case empty
    case error
    case slow

    /// The scenario named by the `-mockScenario` launch argument, `.normal` by default.
    public static var fromLaunchArguments: MockScenario {
        UserDefaults.standard.string(forKey: "mockScenario").flatMap(MockScenario.init(rawValue:)) ?? .normal
    }
}
