import UIKit

/// Focusable Top Shelf grid card cell showing uncropped artwork, category/media pill,
/// multi-selection order badge, title/subtitle, and active focus elevation.
public final class THLTVTopShelfItemCardCell: UICollectionViewCell {
    public static let reuseIdentifier = "THLTVTopShelfItemCardCell"

    private let cardContainer = UIView()
    private let artworkContainer = UIView()
    private let artworkImageView = UIImageView()
    private let categoryBadgeView = UIView()
    private let categoryLabel = UILabel()
    private let mediaBadgeView = UIView()
    private let mediaBadgeLabel = UILabel()
    private let orderBadgeView = UIView()
    private let orderBadgeLabel = UILabel()
    private let checkmarkView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    private var theme: THLTVTopShelfTheme = .darkDefault
    private var isItemSelected: Bool = false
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
    }

    /// Configures a regular selectable Top Shelf item card (supports multi-selection order badge and local/remote media).
    public func configure(
        item: THLTVTopShelfItem,
        isSelected: Bool,
        selectionOrder: Int? = nil,
        localImageURL: URL? = nil,
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        self.isItemSelected = isSelected
        self.currentItemID = item.id

        activeImageTask?.cancel()
        activeImageTask = nil

        titleLabel.text = item.title
        subtitleLabel.text = item.subtitle

        let tagText: String
        if item.mediaKind == .video {
            tagText = item.category
            mediaBadgeLabel.text = "▶ 视频轮播"
            mediaBadgeView.isHidden = false
        } else {
            tagText = item.badge ?? item.category
            mediaBadgeView.isHidden = true
        }
        categoryLabel.text = tagText
        categoryBadgeView.isHidden = tagText.isEmpty

        if let selectionOrder, selectionOrder > 0 {
            orderBadgeLabel.text = "\(selectionOrder)"
            orderBadgeView.isHidden = false
            checkmarkView.isHidden = true
        } else {
            orderBadgeView.isHidden = true
            let checkCfg = UIImage.SymbolConfiguration(pointSize: 30, weight: .bold)
            checkmarkView.image = UIImage(systemName: "checkmark.circle.fill", withConfiguration: checkCfg)
            checkmarkView.isHidden = !isSelected
        }

        if let localImageURL, let localImg = UIImage(contentsOfFile: localImageURL.path) {
            artworkImageView.contentMode = .scaleAspectFill
            artworkImageView.image = localImg
        } else if let bundledName = item.bundledImageName,
                  let rawBundled = THLTVTopShelfResourceBundle.shared.image(named: bundledName) {
            artworkImageView.contentMode = .scaleAspectFit
            artworkImageView.image = rawBundled
        } else {
            artworkImageView.contentMode = .scaleAspectFill
            artworkImageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(
                for: item,
                size: CGSize(width: 960, height: 320),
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

        let prefix = (appDisplayName?.isEmpty == false) ? "\(appDisplayName!) · " : ""
        titleLabel.text = "使用 App 原版 Top Shelf"
        subtitleLabel.text = "\(prefix)保留并展示应用自带的原生 Top Shelf"
        categoryLabel.text = "原版"
        categoryBadgeView.isHidden = false
        mediaBadgeView.isHidden = true
        orderBadgeView.isHidden = true

        let checkCfg = UIImage.SymbolConfiguration(pointSize: 30, weight: .bold)
        checkmarkView.image = UIImage(systemName: "checkmark.circle.fill", withConfiguration: checkCfg)
        checkmarkView.isHidden = !isSelected

        if let imageName = previewImageName, !imageName.isEmpty,
           let customImage = UIImage(named: imageName) {
            artworkImageView.contentMode = .scaleAspectFit
            artworkImageView.image = customImage
        } else {
            let placeholder = THLTVTopShelfItem(
                id: "__app_original__",
                title: "App 原版 Top Shelf",
                subtitle: "使用应用原本自带默认展示",
                badge: "原版",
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
        artworkContainer.layer.cornerRadius = 16
        artworkContainer.layer.cornerCurve = .continuous
        artworkContainer.clipsToBounds = true

        artworkImageView.translatesAutoresizingMaskIntoConstraints = false
        artworkImageView.contentMode = .scaleAspectFit
        artworkImageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        artworkImageView.setContentHuggingPriority(.defaultLow, for: .vertical)

        categoryBadgeView.translatesAutoresizingMaskIntoConstraints = false
        categoryBadgeView.layer.cornerRadius = 10
        categoryBadgeView.layer.cornerCurve = .continuous

        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)

        mediaBadgeView.translatesAutoresizingMaskIntoConstraints = false
        mediaBadgeView.layer.cornerRadius = 10
        mediaBadgeView.layer.cornerCurve = .continuous
        mediaBadgeView.isHidden = true

        mediaBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        mediaBadgeLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)

        orderBadgeView.translatesAutoresizingMaskIntoConstraints = false
        orderBadgeView.layer.cornerRadius = 18
        orderBadgeView.layer.cornerCurve = .continuous
        orderBadgeView.isHidden = true

        orderBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        orderBadgeLabel.font = UIFont.systemFont(ofSize: 20, weight: .heavy)
        orderBadgeLabel.textAlignment = .center

        checkmarkView.translatesAutoresizingMaskIntoConstraints = false
        checkmarkView.contentMode = .scaleAspectFit
        checkmarkView.layer.cornerRadius = 18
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
        cardContainer.addSubview(artworkContainer)
        artworkContainer.addSubview(artworkImageView)
        cardContainer.addSubview(categoryBadgeView)
        categoryBadgeView.addSubview(categoryLabel)
        cardContainer.addSubview(mediaBadgeView)
        mediaBadgeView.addSubview(mediaBadgeLabel)
        cardContainer.addSubview(orderBadgeView)
        orderBadgeView.addSubview(orderBadgeLabel)
        cardContainer.addSubview(checkmarkView)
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

            mediaBadgeView.topAnchor.constraint(equalTo: artworkContainer.topAnchor, constant: 10),
            mediaBadgeView.leadingAnchor.constraint(equalTo: categoryBadgeView.trailingAnchor, constant: 8),

            mediaBadgeLabel.topAnchor.constraint(equalTo: mediaBadgeView.topAnchor, constant: 5),
            mediaBadgeLabel.bottomAnchor.constraint(equalTo: mediaBadgeView.bottomAnchor, constant: -5),
            mediaBadgeLabel.leadingAnchor.constraint(equalTo: mediaBadgeView.leadingAnchor, constant: 11),
            mediaBadgeLabel.trailingAnchor.constraint(equalTo: mediaBadgeView.trailingAnchor, constant: -11),

            orderBadgeView.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 20),
            orderBadgeView.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -20),
            orderBadgeView.widthAnchor.constraint(greaterThanOrEqualToConstant: 36),
            orderBadgeView.heightAnchor.constraint(equalToConstant: 36),

            orderBadgeLabel.centerYAnchor.constraint(equalTo: orderBadgeView.centerYAnchor),
            orderBadgeLabel.leadingAnchor.constraint(equalTo: orderBadgeView.leadingAnchor, constant: 10),
            orderBadgeLabel.trailingAnchor.constraint(equalTo: orderBadgeView.trailingAnchor, constant: -10),

            checkmarkView.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 20),
            checkmarkView.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -20),
            checkmarkView.widthAnchor.constraint(equalToConstant: 36),
            checkmarkView.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(equalTo: subtitleLabel.topAnchor, constant: -4),

            subtitleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
            subtitleLabel.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -14)
        ])
    }

    private func applyVisualState(focused: Bool) {
        backgroundColor = theme.transparentColor
        contentView.backgroundColor = theme.transparentColor
        cardContainer.backgroundColor = focused ? theme.cardFocusedBackgroundColor : theme.cardBackgroundColor
        artworkContainer.backgroundColor = theme.artworkBackdropColor
        categoryBadgeView.backgroundColor = theme.artworkBadgeBackgroundColor
        categoryLabel.textColor = theme.artworkPrimaryTextColor
        mediaBadgeView.backgroundColor = theme.videoBadgeBackgroundColor
        mediaBadgeLabel.textColor = theme.artworkPrimaryTextColor
        orderBadgeView.backgroundColor = theme.orderBadgeBackgroundColor
        orderBadgeLabel.textColor = theme.accentTextColor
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
            cardContainer.layer.borderWidth = isItemSelected
                ? 3.0
                : THLTVTopShelfLayoutMetrics.normalBorderWidth
            cardContainer.layer.borderColor = (isItemSelected ? theme.accentColor : theme.borderColor).cgColor
            cardContainer.layer.shadowOpacity = 0.0
        }
    }
}
