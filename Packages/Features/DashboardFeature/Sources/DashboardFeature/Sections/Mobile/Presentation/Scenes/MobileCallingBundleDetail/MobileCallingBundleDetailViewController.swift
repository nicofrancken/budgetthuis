import DesignSystem
import Foundation
import Localization
import SwiftUI
import UIKit

/// The detail screen of a calling Bundle, written in UIKit: the total of its usage card and the usage per day that adds up
/// to it. The cards are built here from the design system's tokens (colours, spacing, radius); the design system's own
/// components are SwiftUI and are not used.
final class MobileCallingBundleDetailViewController: UIViewController {
    private let detail: MobileBundle
    private let theme: Theme

    private let scrollView = UIScrollView()
    private let stackView = UIStackView()

    /// - Parameter theme: The design system's tokens. UIKit cannot read the SwiftUI environment, so the caller passes the
    ///   theme it reads there.
    init(detail: MobileBundle, theme: Theme) {
        self.detail = detail
        self.theme = theme
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(theme.colors.background.color)

        configureLayout()

        if detail.dailyUsage.isEmpty {
            stackView.addArrangedSubview(makeCard(makeEmptyContent()))
        } else {
            stackView.addArrangedSubview(makeCard(makeTotalContent()))
            stackView.addArrangedSubview(makeCard(makeDaysContent()))
        }
    }

    // MARK: - Layout

    private func configureLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        stackView.axis = .vertical
        stackView.spacing = theme.spacing.l
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: theme.spacing.l),
            stackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -theme.spacing.l),
            stackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: theme.spacing.l),
            stackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -theme.spacing.l),
            stackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -2 * theme.spacing.l),
        ])
    }

    // MARK: - Cards

    /// The card look of the design system: surface colour, card radius and a soft shadow.
    private func makeCard(_ content: UIView) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor(theme.colors.surface.color)
        card.layer.cornerRadius = theme.radius.card
        card.layer.cornerCurve = .continuous
        card.layer.shadowColor = UIColor(theme.colors.shadow.color).cgColor
        card.layer.shadowOpacity = 1
        card.layer.shadowRadius = 8
        card.layer.shadowOffset = CGSize(width: 0, height: 2)

        content.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: card.topAnchor, constant: theme.spacing.l),
            content.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -theme.spacing.l),
            content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: theme.spacing.l),
            content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -theme.spacing.l),
        ])
        return card
    }

    private func makeTotalContent() -> UIView {
        let title = makeLabel(localized("detail.total"), style: .body)

        let icon = UIImageView(image: UIImage(systemName: "phone.fill"))
        icon.tintColor = UIColor(theme.colors.textPrimary.color)
        icon.setContentHuggingPriority(.required, for: .horizontal)
        icon.setContentCompressionResistancePriority(.required, for: .horizontal)

        let value = makeLabel(detail.totalText(), style: .title2, weight: .heavy, width: .condensed)
        let valueRow = UIStackView(arrangedSubviews: [icon, value])
        valueRow.axis = .horizontal
        valueRow.alignment = .center
        valueRow.spacing = theme.spacing.s

        let content = UIStackView(arrangedSubviews: [title, valueRow])
        content.axis = .vertical
        content.alignment = .leading
        content.spacing = theme.spacing.s
        content.isAccessibilityElement = true
        content.accessibilityLabel = "\(title.text ?? ""), \(detail.totalText())"
        return content
    }

    private func makeDaysContent() -> UIView {
        let content = UIStackView()
        content.axis = .vertical
        content.spacing = theme.spacing.s

        for (index, day) in detail.dailyUsageMostRecentFirst.enumerated() {
            if index > 0 {
                content.addArrangedSubview(makeSeparator())
            }
            content.addArrangedSubview(makeRow(for: day))
        }
        return content
    }

    private func makeRow(for day: MobileBundleDailyUsage) -> UIView {
        let date = makeLabel(day.dateText(), style: .body)
        let value = makeLabel(day.valueText(unit: detail.unit), style: .body)
        value.textAlignment = .right
        value.setContentHuggingPriority(.required, for: .horizontal)
        value.setContentCompressionResistancePriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [date, value])
        row.axis = .horizontal
        row.alignment = .firstBaseline
        row.spacing = theme.spacing.s
        row.isAccessibilityElement = true
        row.accessibilityLabel = day.accessibilityText(unit: detail.unit)
        return row
    }

    private func makeSeparator() -> UIView {
        HairlineView(color: theme.colors.track)
    }

    private func makeEmptyContent() -> UIView {
        let icon = UIImageView(image: UIImage(systemName: "phone.fill"))
        icon.tintColor = UIColor(theme.colors.textPrimary.color)

        let title = makeLabel(localized("detail.empty.title"), style: .body, weight: .semibold)
        title.textAlignment = .center
        let message = makeLabel(localized("detail.empty.message"), style: .footnote, color: theme.colors.textSecondary)
        message.textAlignment = .center

        let content = UIStackView(arrangedSubviews: [icon, title, message])
        content.axis = .vertical
        content.alignment = .center
        content.spacing = theme.spacing.s
        return content
    }

    // MARK: - Labels

    private func makeLabel(
        _ text: String,
        style: UIFont.TextStyle,
        weight: UIFont.Weight = .regular,
        width: UIFont.Width = .standard,
        color: ColorToken? = nil
    ) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFontMetrics(forTextStyle: style).scaledFont(
            for: .systemFont(ofSize: UIFont.preferredFont(forTextStyle: style).pointSize, weight: weight, width: width)
        )
        label.adjustsFontForContentSizeCategory = true
        label.textColor = UIColor((color ?? theme.colors.textPrimary).color)
        label.numberOfLines = 0
        return label
    }
}

/// A line one physical pixel thick. The thickness follows the display scale of the screen the view is on.
private final class HairlineView: UIView {
    private lazy var heightConstraint = heightAnchor.constraint(equalToConstant: 1)

    init(color: ColorToken) {
        super.init(frame: .zero)
        backgroundColor = UIColor(color.color)
        heightConstraint.isActive = true
        updateThickness()
        registerForTraitChanges([UITraitDisplayScale.self]) { (view: HairlineView, _) in
            view.updateThickness()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    private func updateThickness() {
        let scale = traitCollection.displayScale
        heightConstraint.constant = scale > 0 ? 1 / scale : 1
    }
}
