import UIKit

/// Focusable Top Shelf grid card cell showing clean artwork, ordinal index badge,
/// video/order status indicators, and active focus elevation without text clutter.
public final class THLTVTopShelfItemCardCell: UICollectionViewCell {
    public static let reuseIdentifier = "THLTVTopShelfItemCardCell"

    private let cardContainer = UIView()
    private let artworkContainer = UIView()
    private let artworkImageView = UIImageView()
    private let topHighlightLine = UIView()
    private let categoryBadgeView = UIView()
    private let categoryLabel = UILabel()
    private let mediaBadgeView = UIView()
    private let mediaBadgeLabel = UILabel()
    private let orderBadgeView = UIView()
    private let orderBadgeLabel = UILabel()
    private let checkmarkView = UIImageView()

    private var theme: THLTVTopShelfTheme = .darkDefault
    private var isItemSelected: Bool = false
    private var isClockBadge: Bool = false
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
        orderBadgeView.isHidden = true
        mediaBadgeView.isHidden = true
        isClockBadge = false
    }

    /// Configures a regular selectable Top Shelf item card (pure artwork + ordinal badge).
    public func configure(
        item: THLTVTopShelfItem,
        indexNumber: Int = 1,
        isSelected: Bool,
        selectionOrder: Int? = nil,
        localImageURL: URL? = nil,
        renderSize: CGSize = CGSize(width: 820, height: 332),
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        self.isItemSelected = isSelected
        self.currentItemID = item.id
        self.isClockBadge = (item.artworkStyle?.isClockTheme == true && item.mediaKind != .video)

        activeImageTask?.cancel()
        activeImageTask = nil

        categoryLabel.text = String(format: "#%02d", max(1, indexNumber))
        categoryBadgeView.isHidden = false
        if item.mediaKind == .video {
            mediaBadgeLabel.text = "▶ 视频"
            mediaBadgeView.isHidden = false
        } else if item.artworkStyle?.isClockTheme == true {
            mediaBadgeLabel.text = "🕒 实时"
            mediaBadgeView.isHidden = false
        } else {
            mediaBadgeView.isHidden = true
        }

        if let selectionOrder, selectionOrder > 0 {
            orderBadgeLabel.text = "\(selectionOrder)"
            orderBadgeView.isHidden = false
            checkmarkView.isHidden = true
        } else {
            orderBadgeView.isHidden = true
            let checkCfg = UIImage.SymbolConfiguration(pointSize: 26, weight: .bold)
            checkmarkView.image = UIImage(systemName: "checkmark.circle.fill", withConfiguration: checkCfg)
            checkmarkView.isHidden = !isSelected
        }

        if let localImageURL, let localImg = UIImage(contentsOfFile: localImageURL.path) {
            artworkImageView.contentMode = .scaleAspectFill
            artworkImageView.image = localImg
        } else if let bundledName = item.bundledImageName,
                  let rawBundled = THLTVTopShelfResourceBundle.shared.image(named: bundledName) {
            artworkImageView.contentMode = .scaleAspectFill
            artworkImageView.image = rawBundled
        } else {
            artworkImageView.contentMode = .scaleAspectFill
            let safeSize = CGSize(width: max(320, renderSize.width), height: max(220, renderSize.height))
            artworkImageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(
                for: item,
                size: safeSize,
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

    /// Configures the special card representing the host app's original built-in Top Shelf.
    public func configureAppOriginal(
        appDisplayName: String?,
        previewImageName: String?,
        isSelected: Bool,
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        self.isItemSelected = isSelected
        self.currentItemID = "__app_original__"

        activeImageTask?.cancel()
        activeImageTask = nil

        categoryLabel.text = "默认"
        categoryBadgeView.isHidden = false
        mediaBadgeView.isHidden = true
        orderBadgeView.isHidden = true

        let checkCfg = UIImage.SymbolConfiguration(pointSize: 26, weight: .bold)
        checkmarkView.image = UIImage(systemName: "checkmark.circle.fill", withConfiguration: checkCfg)
        checkmarkView.isHidden = !isSelected

        if let imageName = previewImageName, !imageName.isEmpty,
           let customImage = UIImage(named: imageName) {
            artworkImageView.contentMode = .scaleAspectFit
            artworkImageView.image = customImage
        } else {
            let placeholder = THLTVTopShelfItem(
                id: "__app_original__",
                title: "App 默认画面",
                subtitle: "使用应用原本自带的桌面展示",
                badge: "默认",
                artworkStyle: .minimalGeo,
                symbolName: "app.badge.checkmark.fill"
            )
            artworkImageView.contentMode = .scaleAspectFill
            artworkImageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(
                for: placeholder,
                size: CGSize(width: 960, height: 320),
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

        artworkContainer.translatesAutoresizingMaskIntoConstraints = false
        artworkContainer.layer.cornerRadius = 8
        artworkContainer.layer.cornerCurve = .continuous
        artworkContainer.clipsToBounds = true

        artworkImageView.translatesAutoresizingMaskIntoConstraints = false
        artworkImageView.contentMode = .scaleAspectFill

        topHighlightLine.translatesAutoresizingMaskIntoConstraints = false
        topHighlightLine.isUserInteractionEnabled = false

        categoryBadgeView.translatesAutoresizingMaskIntoConstraints = false
        categoryBadgeView.layer.cornerRadius = 5
        categoryBadgeView.layer.cornerCurve = .continuous
        categoryBadgeView.layer.borderWidth = 1.0

        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .heavy)

        mediaBadgeView.translatesAutoresizingMaskIntoConstraints = false
        mediaBadgeView.layer.cornerRadius = 5
        mediaBadgeView.layer.cornerCurve = .continuous
        mediaBadgeView.isHidden = true

        mediaBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        mediaBadgeLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)

        orderBadgeView.translatesAutoresizingMaskIntoConstraints = false
        orderBadgeView.layer.cornerRadius = 6
        orderBadgeView.layer.cornerCurve = .continuous
        orderBadgeView.isHidden = true

        orderBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        orderBadgeLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 18, weight: .heavy)
        orderBadgeLabel.textAlignment = .center

        checkmarkView.translatesAutoresizingMaskIntoConstraints = false
        checkmarkView.contentMode = .scaleAspectFit
        checkmarkView.layer.cornerRadius = 6
        checkmarkView.layer.cornerCurve = .continuous

        contentView.addSubview(cardContainer)
        cardContainer.addSubview(artworkContainer)
        artworkContainer.addSubview(artworkImageView)
        artworkContainer.addSubview(topHighlightLine)
        cardContainer.addSubview(categoryBadgeView)
        categoryBadgeView.addSubview(categoryLabel)
        cardContainer.addSubview(mediaBadgeView)
        mediaBadgeView.addSubview(mediaBadgeLabel)
        cardContainer.addSubview(orderBadgeView)
        orderBadgeView.addSubview(orderBadgeLabel)
        cardContainer.addSubview(checkmarkView)

        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            artworkContainer.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 2.5),
            artworkContainer.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 2.5),
            artworkContainer.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -2.5),
            artworkContainer.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -2.5),

            artworkImageView.topAnchor.constraint(equalTo: artworkContainer.topAnchor),
            artworkImageView.leadingAnchor.constraint(equalTo: artworkContainer.leadingAnchor),
            artworkImageView.trailingAnchor.constraint(equalTo: artworkContainer.trailingAnchor),
            artworkImageView.bottomAnchor.constraint(equalTo: artworkContainer.bottomAnchor),

            topHighlightLine.topAnchor.constraint(equalTo: artworkContainer.topAnchor),
            topHighlightLine.leadingAnchor.constraint(equalTo: artworkContainer.leadingAnchor),
            topHighlightLine.trailingAnchor.constraint(equalTo: artworkContainer.trailingAnchor),
            topHighlightLine.heightAnchor.constraint(equalToConstant: 1.5),

            categoryBadgeView.topAnchor.constraint(equalTo: artworkContainer.topAnchor, constant: 10),
            categoryBadgeView.leadingAnchor.constraint(equalTo: artworkContainer.leadingAnchor, constant: 10),

            categoryLabel.topAnchor.constraint(equalTo: categoryBadgeView.topAnchor, constant: 4),
            categoryLabel.bottomAnchor.constraint(equalTo: categoryBadgeView.bottomAnchor, constant: -4),
            categoryLabel.leadingAnchor.constraint(equalTo: categoryBadgeView.leadingAnchor, constant: 9),
            categoryLabel.trailingAnchor.constraint(equalTo: categoryBadgeView.trailingAnchor, constant: -9),

            mediaBadgeView.topAnchor.constraint(equalTo: artworkContainer.topAnchor, constant: 10),
            mediaBadgeView.leadingAnchor.constraint(equalTo: categoryBadgeView.trailingAnchor, constant: 6),

            mediaBadgeLabel.topAnchor.constraint(equalTo: mediaBadgeView.topAnchor, constant: 4),
            mediaBadgeLabel.bottomAnchor.constraint(equalTo: mediaBadgeView.bottomAnchor, constant: -4),
            mediaBadgeLabel.leadingAnchor.constraint(equalTo: mediaBadgeView.leadingAnchor, constant: 9),
            mediaBadgeLabel.trailingAnchor.constraint(equalTo: mediaBadgeView.trailingAnchor, constant: -9),

            orderBadgeView.topAnchor.constraint(equalTo: artworkContainer.topAnchor, constant: 10),
            orderBadgeView.trailingAnchor.constraint(equalTo: artworkContainer.trailingAnchor, constant: -10),
            orderBadgeView.widthAnchor.constraint(greaterThanOrEqualToConstant: 32),
            orderBadgeView.heightAnchor.constraint(equalToConstant: 32),

            orderBadgeLabel.centerYAnchor.constraint(equalTo: orderBadgeView.centerYAnchor),
            orderBadgeLabel.leadingAnchor.constraint(equalTo: orderBadgeView.leadingAnchor, constant: 8),
            orderBadgeLabel.trailingAnchor.constraint(equalTo: orderBadgeView.trailingAnchor, constant: -8),

            checkmarkView.topAnchor.constraint(equalTo: artworkContainer.topAnchor, constant: 10),
            checkmarkView.trailingAnchor.constraint(equalTo: artworkContainer.trailingAnchor, constant: -10),
            checkmarkView.widthAnchor.constraint(equalToConstant: 32),
            checkmarkView.heightAnchor.constraint(equalToConstant: 32)
        ])
    }

    private func applyVisualState(focused: Bool) {
        backgroundColor = theme.transparentColor
        contentView.backgroundColor = theme.transparentColor
        cardContainer.backgroundColor = focused ? theme.cardFocusedBackgroundColor : theme.cardBackgroundColor
        artworkContainer.backgroundColor = theme.artworkBackdropColor
        topHighlightLine.backgroundColor = focused ? theme.focusedBorderColor.withAlphaComponent(0.75) : theme.artworkGlowColor
        categoryBadgeView.backgroundColor = theme.previewOverlayColor
        categoryBadgeView.layer.borderColor = theme.borderColor.cgColor
        categoryLabel.textColor = theme.artworkPrimaryTextColor
        mediaBadgeView.backgroundColor = isClockBadge ? theme.accentColor : theme.videoBadgeBackgroundColor
        mediaBadgeLabel.textColor = theme.artworkPrimaryTextColor
        orderBadgeView.backgroundColor = theme.orderBadgeBackgroundColor
        orderBadgeLabel.textColor = theme.accentTextColor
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
            cardContainer.layer.borderWidth = isItemSelected
                ? 3.0
                : THLTVTopShelfLayoutMetrics.normalBorderWidth
            cardContainer.layer.borderColor = (isItemSelected ? theme.accentColor : theme.borderColor).cgColor
            cardContainer.layer.shadowOpacity = 0.0
        }
    }
}
