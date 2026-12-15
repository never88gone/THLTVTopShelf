import UIKit

/// Focusable tvOS App Icon card cell displaying a 5:3 Apple TV icon preview and active checkmark.
public final class THLTVAppIconCardCell: UICollectionViewCell {
    public static let reuseIdentifier = "THLTVAppIconCardCell"

    private let cardContainer = UIView()
    private let previewContainer = UIView()
    private let previewImageView = UIImageView()
    private let checkmarkView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    private var theme: THLTVTopShelfTheme = .darkDefault
    private var isOptionSelected: Bool = false

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func configure(
        option: THLTVAppIconOption,
        isSelected: Bool,
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        self.isOptionSelected = isSelected

        titleLabel.text = option.title
        subtitleLabel.text = option.subtitle.isEmpty ? "点击立即设为桌面图标" : option.subtitle

        let checkCfg = UIImage.SymbolConfiguration(pointSize: 30, weight: .bold)
        checkmarkView.image = UIImage(systemName: "checkmark.circle.fill", withConfiguration: checkCfg)
        checkmarkView.isHidden = !isSelected

        if let localName = option.previewImageName, !localName.isEmpty,
           let localImg = UIImage(named: localName) {
            previewImageView.contentMode = .scaleAspectFill
            previewImageView.image = localImg
        } else if let bundledName = option.bundledPreviewImageName, !bundledName.isEmpty,
                  let bundledImg = THLTVTopShelfResourceBundle.shared.image(named: bundledName) {
            previewImageView.contentMode = .scaleAspectFill
            previewImageView.image = bundledImg
        } else {
            let fallbackItem = THLTVTopShelfItem(
                id: option.id,
                title: option.title,
                subtitle: option.subtitle,
                artworkStyle: .auroraCinema,
                symbolName: "app.fill"
            )
            previewImageView.contentMode = .scaleAspectFill
            previewImageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(
                for: fallbackItem,
                size: CGSize(width: 800, height: 480),
                theme: theme
            )
        }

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

        previewContainer.translatesAutoresizingMaskIntoConstraints = false
        previewContainer.layer.cornerRadius = 18
        previewContainer.layer.cornerCurve = .continuous
        previewContainer.clipsToBounds = true

        previewImageView.translatesAutoresizingMaskIntoConstraints = false
        previewImageView.contentMode = .scaleAspectFill
        previewImageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        previewImageView.setContentHuggingPriority(.defaultLow, for: .vertical)

        checkmarkView.translatesAutoresizingMaskIntoConstraints = false
        checkmarkView.contentMode = .scaleAspectFit
        checkmarkView.layer.cornerRadius = 19
        checkmarkView.layer.cornerCurve = .continuous

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.numberOfLines = 1
        titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        titleLabel.setContentHuggingPriority(.required, for: .vertical)

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.font = UIFont.systemFont(ofSize: 18, weight: .regular)
        subtitleLabel.numberOfLines = 1
        subtitleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        subtitleLabel.setContentHuggingPriority(.required, for: .vertical)

        contentView.addSubview(cardContainer)
        cardContainer.addSubview(previewContainer)
        previewContainer.addSubview(previewImageView)
        cardContainer.addSubview(checkmarkView)
        cardContainer.addSubview(titleLabel)
        cardContainer.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            previewContainer.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 14),
            previewContainer.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 14),
            previewContainer.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -14),
            previewContainer.bottomAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -14),

            previewImageView.topAnchor.constraint(equalTo: previewContainer.topAnchor),
            previewImageView.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor),
            previewImageView.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor),
            previewImageView.bottomAnchor.constraint(equalTo: previewContainer.bottomAnchor),

            checkmarkView.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 24),
            checkmarkView.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -24),
            checkmarkView.widthAnchor.constraint(equalToConstant: 38),
            checkmarkView.heightAnchor.constraint(equalToConstant: 38),

            titleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 18),
            titleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -18),
            titleLabel.bottomAnchor.constraint(equalTo: subtitleLabel.topAnchor, constant: -4),

            subtitleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 18),
            subtitleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -18),
            subtitleLabel.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -16)
        ])
    }

    private func applyVisualState(focused: Bool) {
        backgroundColor = theme.transparentColor
        contentView.backgroundColor = theme.transparentColor
        cardContainer.backgroundColor = focused ? theme.cardFocusedBackgroundColor : theme.cardBackgroundColor
        previewContainer.backgroundColor = theme.artworkBackdropColor
        titleLabel.textColor = theme.primaryTextColor
        subtitleLabel.textColor = theme.secondaryTextColor
        checkmarkView.backgroundColor = theme.artworkPrimaryTextColor
        checkmarkView.tintColor = theme.accentColor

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
