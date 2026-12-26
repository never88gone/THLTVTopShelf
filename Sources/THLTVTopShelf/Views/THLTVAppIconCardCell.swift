import UIKit

/// Focusable tvOS App Icon card cell displaying a compact 5:3 icon preview,
/// ordinal index badge, and active selection checkmark (no title/description clutter).
public final class THLTVAppIconCardCell: UICollectionViewCell {
    public static let reuseIdentifier = "THLTVAppIconCardCell"

    private let cardContainer = UIView()
    private let previewContainer = UIView()
    private let previewImageView = UIImageView()
    private let topHighlightLine = UIView()
    private let indexBadgeView = UIView()
    private let indexBadgeLabel = UILabel()
    private let checkmarkView = UIImageView()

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
        indexNumber: Int = 1,
        isSelected: Bool,
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        self.isOptionSelected = isSelected

        indexBadgeLabel.text = String(format: "#%02d", max(1, indexNumber))

        let checkCfg = UIImage.SymbolConfiguration(pointSize: 26, weight: .bold)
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
        previewContainer.layer.cornerRadius = 8
        previewContainer.layer.cornerCurve = .continuous
        previewContainer.clipsToBounds = true

        previewImageView.translatesAutoresizingMaskIntoConstraints = false
        previewImageView.contentMode = .scaleAspectFill

        topHighlightLine.translatesAutoresizingMaskIntoConstraints = false
        topHighlightLine.isUserInteractionEnabled = false

        indexBadgeView.translatesAutoresizingMaskIntoConstraints = false
        indexBadgeView.layer.cornerRadius = 5
        indexBadgeView.layer.cornerCurve = .continuous
        indexBadgeView.layer.borderWidth = 1.0

        indexBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        indexBadgeLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .heavy)

        checkmarkView.translatesAutoresizingMaskIntoConstraints = false
        checkmarkView.contentMode = .scaleAspectFit
        checkmarkView.layer.cornerRadius = 6
        checkmarkView.layer.cornerCurve = .continuous

        contentView.addSubview(cardContainer)
        cardContainer.addSubview(previewContainer)
        previewContainer.addSubview(previewImageView)
        previewContainer.addSubview(topHighlightLine)
        cardContainer.addSubview(indexBadgeView)
        indexBadgeView.addSubview(indexBadgeLabel)
        cardContainer.addSubview(checkmarkView)

        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            previewContainer.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 2.5),
            previewContainer.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 2.5),
            previewContainer.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -2.5),
            previewContainer.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -2.5),

            previewImageView.topAnchor.constraint(equalTo: previewContainer.topAnchor),
            previewImageView.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor),
            previewImageView.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor),
            previewImageView.bottomAnchor.constraint(equalTo: previewContainer.bottomAnchor),

            topHighlightLine.topAnchor.constraint(equalTo: previewContainer.topAnchor),
            topHighlightLine.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor),
            topHighlightLine.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor),
            topHighlightLine.heightAnchor.constraint(equalToConstant: 1.5),

            indexBadgeView.topAnchor.constraint(equalTo: previewContainer.topAnchor, constant: 10),
            indexBadgeView.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor, constant: 10),

            indexBadgeLabel.topAnchor.constraint(equalTo: indexBadgeView.topAnchor, constant: 4),
            indexBadgeLabel.bottomAnchor.constraint(equalTo: indexBadgeView.bottomAnchor, constant: -4),
            indexBadgeLabel.leadingAnchor.constraint(equalTo: indexBadgeView.leadingAnchor, constant: 9),
            indexBadgeLabel.trailingAnchor.constraint(equalTo: indexBadgeView.trailingAnchor, constant: -9),

            checkmarkView.topAnchor.constraint(equalTo: previewContainer.topAnchor, constant: 10),
            checkmarkView.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor, constant: -10),
            checkmarkView.widthAnchor.constraint(equalToConstant: 32),
            checkmarkView.heightAnchor.constraint(equalToConstant: 32)
        ])
    }

    private func applyVisualState(focused: Bool) {
        backgroundColor = theme.transparentColor
        contentView.backgroundColor = theme.transparentColor
        cardContainer.backgroundColor = focused ? theme.cardFocusedBackgroundColor : theme.cardBackgroundColor
        previewContainer.backgroundColor = theme.artworkBackdropColor
        topHighlightLine.backgroundColor = focused ? theme.focusedBorderColor.withAlphaComponent(0.75) : theme.artworkGlowColor
        indexBadgeView.backgroundColor = theme.previewOverlayColor
        indexBadgeView.layer.borderColor = theme.borderColor.cgColor
        indexBadgeLabel.textColor = theme.artworkPrimaryTextColor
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
