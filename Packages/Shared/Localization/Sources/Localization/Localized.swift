import Foundation

/// Looks up a string in the String Catalog of the module that calls this function.
///
/// Every Swift package keeps its own resources in its own bundle, so there is no single bundle to look in.
/// The default `#bundle` argument is expanded at the call site, which makes `localized("key")` resolve against
/// the calling module's `Localizable.xcstrings` without the caller naming a bundle.
///
/// The file that calls `localized` needs `import Foundation` (or `import SwiftUI`, which includes it), because
/// the `#bundle` default is expanded in that file and the macro has to be visible there.
///
/// Interpolations work like in `String(localized:)`:
/// ```swift
/// localized("renewal.days \(days)")   // key "renewal.days %lld", with plural variations in the catalog
/// ```
///
/// - Parameters:
///   - key: The catalog key, optionally with interpolations.
///   - table: The string table, `Localizable` by default.
///   - bundle: Only pass this to look in another module's resources.
///   - locale: The locale used for formatting interpolated values.
public func localized(
    _ key: String.LocalizationValue,
    table: String? = nil,
    bundle: Bundle = #bundle,
    locale: Locale = .current
) -> String {
    String(localized: key, table: table, bundle: bundle, locale: locale)
}
