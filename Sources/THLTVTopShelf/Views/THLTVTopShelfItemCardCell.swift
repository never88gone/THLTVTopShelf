import UIKit

/// Focusable Top Shelf content card cell showing uncropped wide artwork or fitted poster,
/// category pill, metadata, and selection order badge.
public final class THLTVTopShelfItemCardCell: UICollectionViewCell {
    public static let reuseIdentifier = "THLTVTopShelfItemCardCell"

    private let cardContainer = UIView()
    private let artworkContainer = UIView()
    private let artworkImageView = UIImageView()
    private let categoryBadgeView = UIView()
    private let categoryLabel = UILabel()
    private let orderBadgeView = UIView()
    private let orderLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    private var theme: THLTVTopShelfTheme = .darkDefault
    private var selectionOrder: Int?
    private var activeImageTask: URLSessionDataTask?
    private var currentItemID: String?

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func prepareForReuse() {
        super.prepareForReuse()
        activeImageTask?.cancel()
        activeImageTask = nil
        currentItemID = nil
        artworkImageView.image = nil
    }

    public func configure(
        item: THLTVTopShelfItem,
        selectionOrder: Int?,
        imageShape: THLTVTopShelfImageShape,
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        self.selectionOrder = selectionOrder
        self.currentItemID = item.id

        activeImageTask?.cancel()
        activeImageTask = nil

        titleLabel.text = item.title
        subtitleLabel.text = item.subtitle

        let tagText = item.badge ?? item.category
        if !tagText.isEmpty {
            categoryLabel.text = tagText
            categoryBadgeView.isHidden = false
        } else {
            categoryBadgeView.isHidden = true
        }

        if let order = selectionOrder {
            orderLabel.text = "\(order)"
            orderBadgeView.isHidden = false
        } else {
            orderBadgeView.isHidden = true
        }

        // Preserve full wide banner content when rendering bundled 2320x720 artworks
        let isBundledBanner = (item.bundledImageName != nil && imageShape == .hdtv)
        if let bundledName = item.bundledImageName, isBundledBanner,
           let rawBundled = THLTVTopShelfResourceBundle.shared.image(named: bundledName) {
            artworkImageView.contentMode = .scaleAspectFit
            artworkImageView.image = rawBundled
        } else {
            artworkImageView.contentMode = .scaleAspectFill
            let previewSize = previewRenderSize(for: imageShape)
            artworkImageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(
                for: item,
                size: previewSize,
                theme: theme
            )
        }

        if let rawURL = item.imageURLString, !rawURL.isEmpty {
            let expectedID = item.id
            activeImageTask = THLTVTopShelfRemoteImageLoader.shared.loadImage(from: rawURL) { [weak self] loaded in
                guard let self = self, self.currentItemID == expectedID, let loaded = loaded else {
                    return
                }
                self.artworkImageView.contentMode = .scaleAspectFill
                self.artworkImageView.image = loaded
            }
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

    private func previewRenderSize(for shape: THLTVTopShelfImageShape) -> CGSize {
        switch shape {
        case .hdtv:
            return CGSize(width: 640, height: 360)
        case .poster:
            return CGSize(width: 400, height: 600)
        case .square:
            return CGSize(width: 480, height: 480)
        }
    }

    private func setupViews() {
        clipsToBounds = false
        contentView.clipsToBounds = false

        cardContainer.translatesAutoresizingMaskIntoConstraints = false
        cardContainer.layer.cornerRadius = THLTVTopShelfLayoutMetrics.cardCornerRadius
        cardContainer.layer.cornerCurve = .continuous
        cardContainer.clipsToBounds = false

        artworkContainer.translatesAutoresizingMaskIntoConstraints = false
        artworkContainer.layer.cornerRadius = 16
        artworkContainer.layer.cornerCurve = .continuous
        artworkContainer.clipsToBounds = true

        artworkImageView.translatesAutoresizingMaskIntoConstraints = false
        artworkImageView.contentMode = .scaleAspectFill

        categoryBadgeView.translatesAutoresizingMaskIntoConstraints = false
        categoryBadgeView.layer.cornerRadius = 10
        categoryBadgeView.layer.cornerCurve = .continuous

        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)

        orderBadgeView.translatesAutoresizingMaskIntoConstraints = false
        orderBadgeView.layer.cornerRadius = 21
        orderBadgeView.layer.cornerCurve = .continuous

        orderLabel.translatesAutoresizingMaskIntoConstraints = false
        orderLabel.font = UIFont.systemFont(ofSize: 22, weight: .heavy)
        orderLabel.textAlignment = .center

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.numberOfLines = 1

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.font = UIFont.systemFont(ofSize: 18, weight: .regular)
        subtitleLabel.numberOfLines = 1

        contentView.addSubview(cardContainer)
        cardContainer.addSubview(artworkContainer)
        artworkContainer.addSubview(artworkImageView)
        cardContainer.addSubview(categoryBadgeView)
        categoryBadgeView.addSubview(categoryLabel)
        cardContainer.addSubview(orderBadgeView)
        orderBadgeView.addSubview(orderLabel)
        cardContainer.addSubview(titleLabel)
        cardContainer.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            artworkContainer.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 12),
            artworkContainer.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 12),
            artworkContainer.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -12),
            artworkContainer.bottomAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -12),

            artworkImageView.topAnchor.constraint(equalTo: artworkContainer.topAnchor),
            artworkImageView.leadingAnchor.constraint(equalTo: artworkContainer.leadingAnchor),
            artworkImageView.trailingAnchor.constraint(equalTo: artworkContainer.trailingAnchor),
            artworkImageView.bottomAnchor.constraint(equalTo: artworkContainer.bottomAnchor),

            categoryBadgeView.topAnchor.constraint(equalTo: artworkContainer.topAnchor, constant: 10),
            categoryBadgeView.leadingAnchor.constraint(equalTo: artworkContainer.leadingAnchor, constant: 10),

            categoryLabel.topAnchor.constraint(equalTo: categoryBadgeView.topAnchor, constant: 5),
            categoryLabel.bottomAnchor.constraint(equalTo: categoryBadgeView.bottomAnchor, constant: -5),
            categoryLabel.leadingAnchor.constraint(equalTo: categoryBadgeView.leadingAnchor, constant: 11),
            categoryLabel.trailingAnchor.constraint(equalTo: categoryBadgeView.trailingAnchor, constant: -11),

            orderBadgeView.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 20),
            orderBadgeView.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -20),
            orderBadgeView.widthAnchor.constraint(equalToConstant: 42),
            orderBadgeView.heightAnchor.constraint(equalToConstant: 42),

            orderLabel.centerXAnchor.constraint(equalTo: orderBadgeView.centerXAnchor),
            orderLabel.centerYAnchor.constraint(equalTo: orderBadgeView.centerYAnchor),

            titleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(equalTo: subtitleLabel.topAnchor, constant: -4),

            subtitleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
            subtitleLabel.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -14)
        ])
    }

    private func applyVisualState(focused: Bool) {
        let isSelected = (selectionOrder != nil)

        backgroundColor = theme.transparentColor
        contentView.backgroundColor = theme.transparentColor
        cardContainer.backgroundColor = focused ? theme.cardFocusedBackgroundColor : theme.cardBackgroundColor
        artworkContainer.backgroundColor = theme.artworkBackdropColor
        categoryBadgeView.backgroundColor = theme.artworkBadgeBackgroundColor
        categoryLabel.textColor = theme.artworkPrimaryTextColor
        titleLabel.textColor = theme.primaryTextColor
        subtitleLabel.textColor = theme.secondaryTextColor
        orderBadgeView.backgroundColor = theme.accentColor
        orderLabel.textColor = theme.accentTextColor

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
            cardContainer.layer.borderWidth = isSelected
                ? 3.0
                : THLTVTopShelfLayoutMetrics.normalBorderWidth
            cardContainer.layer.borderColor = (isSelected ? theme.accentColor : theme.borderColor).cgColor
            cardContainer.layer.shadowOpacity = 0.0
        }
    }
}
