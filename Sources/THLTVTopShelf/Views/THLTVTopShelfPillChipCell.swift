import UIKit

/// Compact focusable pill chip used for styles, aspect ratios, and category filters.
public final class THLTVTopShelfPillChipCell: UICollectionViewCell {
    public static let reuseIdentifier = "THLTVTopShelfPillChipCell"

    private let containerView = UIView()
    private let stackView = UIStackView()
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let activeDotView = UIView()

    private var theme: THLTVTopShelfTheme = .darkDefault
    private var isChipSelected: Bool = false
    private var isChipEnabled: Bool = true

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func configure(
        title: String,
        symbolName: String?,
        isSelected: Bool,
        isEnabled: Bool = true,
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        self.isChipSelected = isSelected
        self.isChipEnabled = isEnabled

        titleLabel.text = title
        if let symbolName = symbolName, !symbolName.isEmpty {
            let cfg = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
            iconImageView.image = UIImage(systemName: symbolName, withConfiguration: cfg)
            iconImageView.isHidden = false
        } else {
            iconImageView.isHidden = true
        }

        activeDotView.isHidden = !isSelected
        alpha = isEnabled ? 1.0 : 0.44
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

    private func setupViews() {
        clipsToBounds = false
        contentView.clipsToBounds = false

        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.layer.cornerCurve = .continuous
        containerView.clipsToBounds = false

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 10

        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.setContentHuggingPriority(.required, for: .horizontal)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        titleLabel.numberOfLines = 1
        titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        activeDotView.translatesAutoresizingMaskIntoConstraints = false
        activeDotView.layer.cornerRadius = 5
        activeDotView.layer.cornerCurve = .continuous

        contentView.addSubview(containerView)
        containerView.addSubview(stackView)
        stackView.addArrangedSubview(iconImageView)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(activeDotView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            stackView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: containerView.leadingAnchor, constant: 18),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -18),

            activeDotView.widthAnchor.constraint(equalToConstant: 10),
            activeDotView.heightAnchor.constraint(equalToConstant: 10)
        ])
    }

    private func applyVisualState(focused: Bool) {
        backgroundColor = theme.transparentColor
        contentView.backgroundColor = theme.transparentColor
        containerView.layer.cornerRadius = max(18.0, bounds.height * 0.5)

        if focused {
            containerView.backgroundColor = theme.chipFocusedBackgroundColor
            titleLabel.textColor = theme.chipFocusedTextColor
            iconImageView.tintColor = theme.chipFocusedTextColor
            activeDotView.backgroundColor = theme.accentColor
            transform = CGAffineTransform(
                scaleX: THLTVTopShelfLayoutMetrics.pillFocusedScale,
                y: THLTVTopShelfLayoutMetrics.pillFocusedScale
            )
            containerView.layer.borderWidth = 3.0
            containerView.layer.borderColor = theme.focusedBorderColor.cgColor
            containerView.layer.shadowColor = theme.shadowColor.cgColor
            containerView.layer.shadowRadius = 18
            containerView.layer.shadowOffset = CGSize(width: 0, height: 10)
            containerView.layer.shadowOpacity = 0.50
        } else {
            containerView.backgroundColor = isChipSelected
                ? theme.chipSelectedBackgroundColor
                : theme.chipBackgroundColor
            titleLabel.textColor = isChipSelected ? theme.primaryTextColor : theme.secondaryTextColor
            iconImageView.tintColor = isChipSelected ? theme.accentColor : theme.secondaryTextColor
            activeDotView.backgroundColor = theme.accentColor
            transform = .identity
            containerView.layer.borderWidth = isChipSelected ? 2.5 : 1.5
            containerView.layer.borderColor = (isChipSelected ? theme.accentColor : theme.borderColor).cgColor
            containerView.layer.shadowOpacity = 0.0
        }
    }
}
