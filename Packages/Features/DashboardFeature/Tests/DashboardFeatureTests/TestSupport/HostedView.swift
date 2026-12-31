import SwiftUI
import UIKit

/// A SwiftUI view shown in a window, so that it lays out and its `.task` runs, plus helpers to look at what it shows.
@MainActor
final class HostedView {
    let window: UIWindow
    let controller: UIViewController

    init(_ view: some View, size: CGSize = CGSize(width: 390, height: 844)) {
        controller = UIHostingController(rootView: view)
        window = UIWindow(frame: CGRect(origin: .zero, size: size))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.view.layoutIfNeeded()
    }

    /// The size the view wants for the width of the window. It is zero when nothing was rendered.
    var fittingSize: CGSize {
        controller.view.sizeThatFits(CGSize(width: window.bounds.width, height: .greatestFiniteMagnitude))
    }

    /// The text of every UIKit label in the view.
    var labelTexts: [String] {
        subviews(of: controller.view).compactMap { ($0 as? UILabel)?.text }
    }

    /// Whether a view controller of this type is part of the screen, for example inside a representable.
    func contains<Controller: UIViewController>(_ type: Controller.Type) -> Bool {
        viewControllers(from: controller).contains { $0 is Controller }
    }

    private func subviews(of view: UIView) -> [UIView] {
        view.subviews.flatMap { [$0] + subviews(of: $0) }
    }

    private func viewControllers(from controller: UIViewController) -> [UIViewController] {
        [controller] + controller.children.flatMap { viewControllers(from: $0) }
    }
}

/// Waits, on the main actor, until `condition` holds. Returns whether it did within `timeout`.
@MainActor
func waitUntil(timeout: Duration = .seconds(2), _ condition: @MainActor () -> Bool) async -> Bool {
    let clock = ContinuousClock()
    let deadline = clock.now + timeout
    while clock.now < deadline {
        if condition() { return true }
        try? await Task.sleep(for: .milliseconds(10))
    }
    return condition()
}
