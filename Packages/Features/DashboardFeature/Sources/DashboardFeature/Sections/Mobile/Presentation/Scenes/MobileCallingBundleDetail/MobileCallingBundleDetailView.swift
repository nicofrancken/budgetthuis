import DesignSystem
import Localization
import SwiftUI

/// The detail screen of a calling Bundle: the UIKit `MobileCallingBundleDetailViewController`, shown in SwiftUI so it can
/// be pushed on the navigation stack.
struct MobileCallingBundleDetailView: View {
    @Environment(\.theme) private var theme
    private let detail: MobileBundle

    init(detail: MobileBundle) {
        self.detail = detail
    }

    var body: some View {
        MobileCallingBundleDetailViewRepresentable(detail: detail, theme: theme)
            .ignoresSafeArea()
            .navigationTitle(localized("usage.card.calling.title"))
            .navigationBarTitleDisplayMode(.inline)
    }
}
