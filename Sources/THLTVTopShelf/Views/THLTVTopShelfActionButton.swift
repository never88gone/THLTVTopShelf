import UIKit

/// Focus-aware tvOS action button driven completely by THLTVTopShelfTheme.
public final class THLTVTopShelfActionButton: UIControl {
    private let contentStack = UIStackView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let theme: THLTVTopShelfTheme
    private let isPrimary: Bool
    private var tapHandler: (() -> Void)?

    public override var canBecomeFocused: Bool {
        isEnabled
    }

    public init(
        title: String,
        symbolName: String? = nil,
        isPrimary: Bool = true,
        theme: THLTVTopShelfTheme,
        onTap: (() -> Void)? = nil
    ) {
        self.theme = theme
        self.isPrimary = isPrimary
        self.tapHandler = onTap
        super.init(frame: .zero)
        setupViews(title: title, symbolName: symbolName)
        applyFocusAppearance(focused: false)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateTitle(_ title: String) {
        titleLabel.text = title
    }

    public override func didUpdateFocus(
        in context: UIFocusUpdateContext,
        with coordinator: UIFocusAnimationCoordinator
    ) {
        super.didUpdateFocus(in: context, with: coordinator)
        let focused = (context.nextFocusedView == self)
        coordinator.addCoordinatedAnimations({
            self.applyFocusAppearance(focused: focused)
        }, completion: nil)
    }

    public override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        super.pressesEnded(presses, with: event)
        if presses.contains(where: { $0.type == .select }) {
            tapHandler?()
            sendActions(for: .primaryActionTriggered)
        }
    }

    private func setupViews(title: String, symbolName: String?) {
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        clipsToBounds = false

        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .horizontal
        contentStack.alignment = .center
        contentStack.spacing = 12
        contentStack.isUserInteractionEnabled = false

        if let symbolName = symbolName, !symbolName.isEmpty {
            let symbolConfig = UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)
            iconView.image = UIImage(systemName: symbolName, withConfiguration: symbolConfig)
            iconView.contentMode = .scaleAspectFit
            contentStack.addArrangedSubview(iconView)
        }

        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 25, weight: .semibold)
        contentStack.addArrangedSubview(titleLabel)

        addSubview(contentStack)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 66),
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 28),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -28),
            contentStack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    private func applyFocusAppearance(focused: Bool) {
        if focused {
            backgroundColor = isPrimary
                ? theme.buttonFocusedBackgroundColor
                : theme.secondaryButtonFocusedBackgroundColor
            titleLabel.textColor = theme.buttonFocusedTextColor
            iconView.tintColor = theme.buttonFocusedTextColor
            transform = CGAffineTransform(
                scaleX: THLTVTopShelfLayoutMetrics.buttonFocusedScale,
                y: THLTVTopShelfLayoutMetrics.buttonFocusedScale
            )
            layer.shadowColor = theme.shadowColor.cgColor
            layer.shadowRadius = 20
            layer.shadowOffset = CGSize(width: 0, height: 12)
            layer.shadowOpacity = 0.45
            layer.borderWidth = 2.0
            layer.borderColor = theme.focusedBorderColor.cgColor
        } else {
            backgroundColor = isPrimary
                ? theme.buttonBackgroundColor
                : theme.secondaryButtonBackgroundColor
            let textColor = isPrimary ? theme.buttonTextColor : theme.primaryTextColor
            titleLabel.textColor = textColor
            iconView.tintColor = textColor
            transform = .identity
            layer.shadowOpacity = 0.0
            layer.borderWidth = isPrimary ? 0.0 : 1.5
            layer.borderColor = theme.borderColor.cgColor
        }
    }
}
