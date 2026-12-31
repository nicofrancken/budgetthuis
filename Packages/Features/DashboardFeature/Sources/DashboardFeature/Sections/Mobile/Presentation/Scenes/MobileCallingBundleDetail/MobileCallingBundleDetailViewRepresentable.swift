import DesignSystem
import SwiftUI

/// Shows `MobileCallingBundleDetailViewController` inside SwiftUI.
struct MobileCallingBundleDetailViewRepresentable: UIViewControllerRepresentable {
    let detail: MobileBundleDetailModel
    let theme: Theme

    func makeUIViewController(context: Context) -> MobileCallingBundleDetailViewController {
        MobileCallingBundleDetailViewController(detail: detail, theme: theme)
    }

    func updateUIViewController(_ uiViewController: MobileCallingBundleDetailViewController, context: Context) {}
}
