import UIKit

/// Focus-aware pill button used across top tabs, style switches, and action triggers.
public final class THLTVTopShelfOptionChipButton: UIButton {
    public var onSelect: (() -> Void)?

    private var theme: THLTVTopShelfTheme
    private var isChipSelected: Bool = false
    private var isProminent: Bool = false

    public init(
        title: String,
        symbolName: String? = nil,
        theme: THLTVTopShelfTheme,
        isProminent: Bool = false
    ) {
        self.theme = theme
        self.isProminent = isProminent
        super.init(frame: .zero)
        setupButton(title: title, symbolName: symbolName)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateTitle(_ title: String, symbolName: String? = nil) {
        setTitle(title, for: .normal)
        if let symbolName, !symbolName.isEmpty {
            let cfg = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
            setImage(UIImage(systemName: symbolName, withConfiguration: cfg), for: .normal)
        } else {
            setImage(nil, for: .normal)
        }
    }

    public func setChipSelected(_ selected: Bool) {
        self.isChipSelected = selected
        applyVisualState(focused: isFocused)
    }

    public func updateTheme(_ theme: THLTVTopShelfTheme) {
        self.theme = theme
        applyVisualState(focused: isFocused)
    }

    public override func didUpdateFocus(
        in context: UIFocusUpdateContext,
        with coordinator: UIFocusAnimationCoordinator
    ) {
        super.didUpdateFocus(in: context, with: coordinator)
        let focused = (context.nextFocusedView == self)
        coordinator.addCoordinatedAnimations({
            self.applyVisualState(focused: focused)
        }, completion: nil)
    }

    private func setupButton(title: String, symbolName: String?) {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous

        titleLabel?.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        contentEdgeInsets = UIEdgeInsets(top: 12, left: 22, bottom: 12, right: 22)
        imageEdgeInsets = UIEdgeInsets(top: 0, left: -6, bottom: 0, right: 6)

        updateTitle(title, symbolName: symbolName)
        addTarget(self, action: #selector(handlePrimaryAction), for: .primaryActionTriggered)
        applyVisualState(focused: false)
    }

    @objc private func handlePrimaryAction() {
        onSelect?()
    }

    private func applyVisualState(focused: Bool) {
        if focused {
            transform = CGAffineTransform(
                scaleX: THLTVTopShelfLayoutMetrics.pillFocusedScale,
                y: THLTVTopShelfLayoutMetrics.pillFocusedScale
            )
            backgroundColor = theme.chipFocusedBackgroundColor
            setTitleColor(theme.chipFocusedTextColor, for: .normal)
            tintColor = theme.chipFocusedTextColor
            layer.borderWidth = 3.0
            layer.borderColor = theme.focusedBorderColor.cgColor
            layer.shadowColor = theme.shadowColor.cgColor
            layer.shadowRadius = 16
            layer.shadowOffset = CGSize(width: 0, height: 10)
            layer.shadowOpacity = 0.48
        } else {
            transform = .identity
            layer.shadowOpacity = 0.0
            if isProminent {
                backgroundColor = theme.buttonBackgroundColor
                setTitleColor(theme.buttonTextColor, for: .normal)
                tintColor = theme.buttonTextColor
                layer.borderWidth = 1.5
                layer.borderColor = theme.focusedBorderColor.withAlphaComponent(0.35).cgColor
            } else if isChipSelected {
                backgroundColor = theme.chipSelectedBackgroundColor
                setTitleColor(theme.primaryTextColor, for: .normal)
                tintColor = theme.accentColor
                layer.borderWidth = 2.5
                layer.borderColor = theme.accentColor.cgColor
            } else {
                backgroundColor = theme.chipBackgroundColor
                setTitleColor(theme.secondaryTextColor, for: .normal)
                tintColor = theme.secondaryTextColor
                layer.borderWidth = THLTVTopShelfLayoutMetrics.normalBorderWidth
                layer.borderColor = theme.borderColor.cgColor
            }
        }
    }
}
