import UIKit

/// Focusable option card used for presets, display styles, and card aspect ratios.
public final class THLTVTopShelfOptionCardCell: UICollectionViewCell {
    public static let reuseIdentifier = "THLTVTopShelfOptionCardCell"

    private let cardContainer = UIView()
    private let iconBadgeView = UIView()
    private let iconImageView = UIImageView()
    private let badgeContainer = UIView()
    private let badgeLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let checkmarkImageView = UIImageView()

    private var theme: THLTVTopShelfTheme = .darkDefault
    private var isOptionSelected: Bool = false
    private var isOptionEnabled: Bool = true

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
        subtitle: String,
        symbolName: String,
        badge: String?,
        isSelected: Bool,
        isEnabled: Bool = true,
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        self.isOptionSelected = isSelected
        self.isOptionEnabled = isEnabled

        titleLabel.text = title
        subtitleLabel.text = subtitle

        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 28, weight: .semibold)
        iconImageView.image = UIImage(systemName: symbolName, withConfiguration: symbolConfig)

        if let badge = badge, !badge.isEmpty {
            badgeLabel.text = badge
            badgeContainer.isHidden = false
        } else {
            badgeContainer.isHidden = true
        }

        let checkConfig = UIImage.SymbolConfiguration(pointSize: 26, weight: .bold)
        checkmarkImageView.image = UIImage(systemName: "checkmark.circle.fill", withConfiguration: checkConfig)
        checkmarkImageView.isHidden = !isSelected

        alpha = isEnabled ? 1.0 : 0.48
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

        cardContainer.translatesAutoresizingMaskIntoConstraints = false
        cardContainer.layer.cornerRadius = THLTVTopShelfLayoutMetrics.cardCornerRadius
        cardContainer.layer.cornerCurve = .continuous
        cardContainer.clipsToBounds = false

        iconBadgeView.translatesAutoresizingMaskIntoConstraints = false
        iconBadgeView.layer.cornerRadius = 14
        iconBadgeView.layer.cornerCurve = .continuous

        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit

        badgeContainer.translatesAutoresizingMaskIntoConstraints = false
        badgeContainer.layer.cornerRadius = 11
        badgeContainer.layer.cornerCurve = .continuous

        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        badgeLabel.font = UIFont.systemFont(ofSize: 17, weight: .bold)

        checkmarkImageView.translatesAutoresizingMaskIntoConstraints = false
        checkmarkImageView.contentMode = .scaleAspectFit

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)
        titleLabel.numberOfLines = 1

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        subtitleLabel.numberOfLines = 2

        contentView.addSubview(cardContainer)
        cardContainer.addSubview(iconBadgeView)
        iconBadgeView.addSubview(iconImageView)
        cardContainer.addSubview(badgeContainer)
        badgeContainer.addSubview(badgeLabel)
        cardContainer.addSubview(checkmarkImageView)
        cardContainer.addSubview(titleLabel)
        cardContainer.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            iconBadgeView.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 16),
            iconBadgeView.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 20),
            iconBadgeView.widthAnchor.constraint(equalToConstant: 46),
            iconBadgeView.heightAnchor.constraint(equalToConstant: 46),

            iconImageView.centerXAnchor.constraint(equalTo: iconBadgeView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconBadgeView.centerYAnchor),

            checkmarkImageView.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 18),
            checkmarkImageView.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -20),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 30),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 30),

            badgeContainer.centerYAnchor.constraint(equalTo: iconBadgeView.centerYAnchor),
            badgeContainer.leadingAnchor.constraint(equalTo: iconBadgeView.trailingAnchor, constant: 12),
            badgeLabel.topAnchor.constraint(equalTo: badgeContainer.topAnchor, constant: 4),
            badgeLabel.bottomAnchor.constraint(equalTo: badgeContainer.bottomAnchor, constant: -4),
            badgeLabel.leadingAnchor.constraint(equalTo: badgeContainer.leadingAnchor, constant: 10),
            badgeLabel.trailingAnchor.constraint(equalTo: badgeContainer.trailingAnchor, constant: -10),

            titleLabel.topAnchor.constraint(equalTo: iconBadgeView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -20),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -20),
            subtitleLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardContainer.bottomAnchor, constant: -14)
        ])
    }

    private func applyVisualState(focused: Bool) {
        backgroundColor = theme.transparentColor
        contentView.backgroundColor = theme.transparentColor

        cardContainer.backgroundColor = focused ? theme.cardFocusedBackgroundColor : theme.cardBackgroundColor
        titleLabel.textColor = theme.primaryTextColor
        subtitleLabel.textColor = theme.secondaryTextColor
        iconBadgeView.backgroundColor = isOptionSelected ? theme.accentColor : theme.badgeBackgroundColor
        iconImageView.tintColor = isOptionSelected ? theme.accentTextColor : theme.primaryTextColor
        badgeContainer.backgroundColor = theme.badgeBackgroundColor
        badgeLabel.textColor = theme.badgeTextColor
        checkmarkImageView.tintColor = theme.accentColor

        if focused {
            transform = CGAffineTransform(
                scaleX: THLTVTopShelfLayoutMetrics.cardFocusedScale,
                y: THLTVTopShelfLayoutMetrics.cardFocusedScale
            )
            cardContainer.layer.borderWidth = THLTVTopShelfLayoutMetrics.focusedBorderWidth
            cardContainer.layer.borderColor = theme.focusedBorderColor.cgColor
            cardContainer.layer.shadowColor = theme.shadowColor.cgColor
            cardContainer.layer.shadowRadius = THLTVTopShelfLayoutMetrics.focusedShadowRadius
            cardContainer.layer.shadowOffset = THLTVTopShelfLayoutMetrics.focusedShadowOffset
            cardContainer.layer.shadowOpacity = THLTVTopShelfLayoutMetrics.focusedShadowOpacity
        } else {
            transform = .identity
            cardContainer.layer.borderWidth = isOptionSelected
                ? 3.0
                : THLTVTopShelfLayoutMetrics.normalBorderWidth
            cardContainer.layer.borderColor = (isOptionSelected ? theme.accentColor : theme.borderColor).cgColor
            cardContainer.layer.shadowOpacity = 0.0
        }
    }
}
