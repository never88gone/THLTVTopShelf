import UIKit

/// Real-time simulated Apple TV home screen Top Shelf preview banner.
public final class THLTVTopShelfPreviewView: UIView {
    private let outerCard = UIView()
    private let screenFrameView = UIView()
    private let topMetaStack = UIStackView()
    private let previewBadgeView = UIView()
    private let previewBadgeLabel = UILabel()
    private let styleSummaryLabel = UILabel()
    private let shelfContentContainer = UIView()
    private let dockHintBar = UIView()

    private let theme: THLTVTopShelfTheme

    public init(theme: THLTVTopShelfTheme) {
        self.theme = theme
        super.init(frame: .zero)
        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Re-renders the live preview according to the current style, aspect ratio, and selected items.
    public func updatePreview(
        style: THLTVTopShelfStyle,
        imageShape: THLTVTopShelfImageShape,
        sectionTitle: String,
        items: [THLTVTopShelfItem],
        appDisplayName: String? = nil,
        originalPreviewImageName: String? = nil
    ) {
        if style == .appOriginal {
            styleSummaryLabel.text = "App 原版 Top Shelf · 展示宿主应用自带原生顶部栏"
            shelfContentContainer.subviews.forEach { $0.removeFromSuperview() }
            renderAppOriginalPreview(
                appDisplayName: appDisplayName,
                originalPreviewImageName: originalPreviewImageName
            )
            return
        }

        let shapeSuffix = style.supportsCustomImageShape ? " · \(imageShape.displayName)" : ""
        styleSummaryLabel.text = "\(style.displayName)\(shapeSuffix) · 共 \(items.count) 项"

        shelfContentContainer.subviews.forEach { $0.removeFromSuperview() }

        guard !items.isEmpty else {
            addEmptyHint()
            return
        }

        switch style {
        case .appOriginal:
            break
        case .sectioned:
            renderSectionedPreview(items: items, imageShape: imageShape, sectionTitle: sectionTitle)
        case .inset:
            renderInsetPreview(items: items)
        case .carousel:
            renderCarouselPreview(items: items)
        }
    }

    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = theme.transparentColor

        outerCard.translatesAutoresizingMaskIntoConstraints = false
        outerCard.backgroundColor = theme.previewContainerBackgroundColor
        outerCard.layer.cornerRadius = 26
        outerCard.layer.cornerCurve = .continuous
        outerCard.layer.borderWidth = 1.5
        outerCard.layer.borderColor = theme.borderColor.cgColor

        screenFrameView.translatesAutoresizingMaskIntoConstraints = false
        screenFrameView.backgroundColor = theme.previewScreenBackgroundColor
        screenFrameView.layer.cornerRadius = 18
        screenFrameView.layer.cornerCurve = .continuous
        screenFrameView.clipsToBounds = true

        topMetaStack.translatesAutoresizingMaskIntoConstraints = false
        topMetaStack.axis = .horizontal
        topMetaStack.alignment = .center
        topMetaStack.spacing = 16

        previewBadgeView.translatesAutoresizingMaskIntoConstraints = false
        previewBadgeView.backgroundColor = theme.accentColor
        previewBadgeView.layer.cornerRadius = 11
        previewBadgeView.layer.cornerCurve = .continuous

        previewBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        previewBadgeLabel.text = "TOP SHELF 实时预览"
        previewBadgeLabel.font = UIFont.systemFont(ofSize: 16, weight: .heavy)
        previewBadgeLabel.textColor = theme.accentTextColor

        styleSummaryLabel.translatesAutoresizingMaskIntoConstraints = false
        styleSummaryLabel.font = UIFont.systemFont(ofSize: 21, weight: .semibold)
        styleSummaryLabel.textColor = theme.secondaryTextColor

        shelfContentContainer.translatesAutoresizingMaskIntoConstraints = false
        shelfContentContainer.backgroundColor = theme.transparentColor

        dockHintBar.translatesAutoresizingMaskIntoConstraints = false
        dockHintBar.backgroundColor = theme.dividerColor
        dockHintBar.layer.cornerRadius = 4

        addSubview(outerCard)
        outerCard.addSubview(topMetaStack)
        previewBadgeView.addSubview(previewBadgeLabel)
        topMetaStack.addArrangedSubview(previewBadgeView)
        topMetaStack.addArrangedSubview(styleSummaryLabel)
        outerCard.addSubview(screenFrameView)
        screenFrameView.addSubview(shelfContentContainer)
        screenFrameView.addSubview(dockHintBar)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: THLTVTopShelfLayoutMetrics.previewHeight),

            outerCard.topAnchor.constraint(equalTo: topAnchor),
            outerCard.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            outerCard.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            outerCard.bottomAnchor.constraint(equalTo: bottomAnchor),

            previewBadgeLabel.topAnchor.constraint(equalTo: previewBadgeView.topAnchor, constant: 6),
            previewBadgeLabel.bottomAnchor.constraint(equalTo: previewBadgeView.bottomAnchor, constant: -6),
            previewBadgeLabel.leadingAnchor.constraint(equalTo: previewBadgeView.leadingAnchor, constant: 14),
            previewBadgeLabel.trailingAnchor.constraint(equalTo: previewBadgeView.trailingAnchor, constant: -14),

            topMetaStack.topAnchor.constraint(equalTo: outerCard.topAnchor, constant: 18),
            topMetaStack.leadingAnchor.constraint(equalTo: outerCard.leadingAnchor, constant: 24),
            topMetaStack.trailingAnchor.constraint(lessThanOrEqualTo: outerCard.trailingAnchor, constant: -24),

            screenFrameView.topAnchor.constraint(equalTo: topMetaStack.bottomAnchor, constant: 14),
            screenFrameView.leadingAnchor.constraint(equalTo: outerCard.leadingAnchor, constant: 24),
            screenFrameView.trailingAnchor.constraint(equalTo: outerCard.trailingAnchor, constant: -24),
            screenFrameView.bottomAnchor.constraint(equalTo: outerCard.bottomAnchor, constant: -20),

            shelfContentContainer.topAnchor.constraint(equalTo: screenFrameView.topAnchor, constant: 14),
            shelfContentContainer.leadingAnchor.constraint(equalTo: screenFrameView.leadingAnchor, constant: 24),
            shelfContentContainer.trailingAnchor.constraint(equalTo: screenFrameView.trailingAnchor, constant: -24),
            shelfContentContainer.bottomAnchor.constraint(equalTo: dockHintBar.topAnchor, constant: -12),

            dockHintBar.centerXAnchor.constraint(equalTo: screenFrameView.centerXAnchor),
            dockHintBar.widthAnchor.constraint(equalToConstant: 240),
            dockHintBar.heightAnchor.constraint(equalToConstant: 8),
            dockHintBar.bottomAnchor.constraint(equalTo: screenFrameView.bottomAnchor, constant: -10)
        ])
    }

    private func renderSectionedPreview(
        items: [THLTVTopShelfItem],
        imageShape: THLTVTopShelfImageShape,
        sectionTitle: String
    ) {
        let headerLabel = UILabel()
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = sectionTitle
        headerLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        headerLabel.textColor = theme.primaryTextColor

        let rowStack = UIStackView()
        rowStack.translatesAutoresizingMaskIntoConstraints = false
        rowStack.axis = .horizontal
        rowStack.alignment = .center
        rowStack.spacing = 22

        shelfContentContainer.addSubview(headerLabel)
        shelfContentContainer.addSubview(rowStack)

        NSLayoutConstraint.activate([
            headerLabel.topAnchor.constraint(equalTo: shelfContentContainer.topAnchor),
            headerLabel.leadingAnchor.constraint(equalTo: shelfContentContainer.leadingAnchor),
            headerLabel.trailingAnchor.constraint(equalTo: shelfContentContainer.trailingAnchor),

            rowStack.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 12),
            rowStack.leadingAnchor.constraint(equalTo: shelfContentContainer.leadingAnchor),
            rowStack.bottomAnchor.constraint(equalTo: shelfContentContainer.bottomAnchor)
        ])

        let cardHeight: CGFloat = 152
        let cardWidth: CGFloat
        switch imageShape {
        case .hdtv:
            cardWidth = 266
        case .poster:
            cardWidth = 104
        case .square:
            cardWidth = 152
        }

        let visibleItems = Array(items.prefix(imageShape == .poster ? 9 : 6))
        for item in visibleItems {
            let tile = makeArtworkImageView(
                item: item,
                renderSize: CGSize(width: cardWidth * 2, height: cardHeight * 2),
                cornerRadius: 12
            )
            NSLayoutConstraint.activate([
                tile.widthAnchor.constraint(equalToConstant: cardWidth),
                tile.heightAnchor.constraint(equalToConstant: cardHeight)
            ])
            rowStack.addArrangedSubview(tile)
        }
    }

    private func renderInsetPreview(items: [THLTVTopShelfItem]) {
        guard let hero = items.first else { return }
        let banner = makeArtworkImageView(
            item: hero,
            renderSize: CGSize(width: 1280, height: 400),
            cornerRadius: 16
        )
        shelfContentContainer.addSubview(banner)

        NSLayoutConstraint.activate([
            banner.topAnchor.constraint(equalTo: shelfContentContainer.topAnchor, constant: 4),
            banner.leadingAnchor.constraint(equalTo: shelfContentContainer.leadingAnchor, constant: 48),
            banner.trailingAnchor.constraint(equalTo: shelfContentContainer.trailingAnchor, constant: -48),
            banner.bottomAnchor.constraint(equalTo: shelfContentContainer.bottomAnchor, constant: -4)
        ])
    }

    private func renderCarouselPreview(items: [THLTVTopShelfItem]) {
        guard let hero = items.first else { return }
        let backdrop = makeArtworkImageView(
            item: hero,
            renderSize: CGSize(width: 1280, height: 520),
            cornerRadius: 16
        )
        shelfContentContainer.addSubview(backdrop)

        let overlay = UIView()
        overlay.translatesAutoresizingMaskIntoConstraints = false
        overlay.backgroundColor = theme.previewOverlayColor
        overlay.layer.cornerRadius = 14
        overlay.layer.cornerCurve = .continuous

        let captionLabel = UILabel()
        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        captionLabel.text = "全屏焦点轮播 · 正在预览：\(hero.title)（共 \(items.count) 张轮播）"
        captionLabel.font = UIFont.systemFont(ofSize: 21, weight: .semibold)
        captionLabel.textColor = theme.artworkPrimaryTextColor

        backdrop.addSubview(overlay)
        overlay.addSubview(captionLabel)

        NSLayoutConstraint.activate([
            backdrop.topAnchor.constraint(equalTo: shelfContentContainer.topAnchor),
            backdrop.leadingAnchor.constraint(equalTo: shelfContentContainer.leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: shelfContentContainer.trailingAnchor),
            backdrop.bottomAnchor.constraint(equalTo: shelfContentContainer.bottomAnchor),

            overlay.leadingAnchor.constraint(equalTo: backdrop.leadingAnchor, constant: 24),
            overlay.bottomAnchor.constraint(equalTo: backdrop.bottomAnchor, constant: -18),
            overlay.trailingAnchor.constraint(lessThanOrEqualTo: backdrop.trailingAnchor, constant: -24),

            captionLabel.topAnchor.constraint(equalTo: overlay.topAnchor, constant: 10),
            captionLabel.bottomAnchor.constraint(equalTo: overlay.bottomAnchor, constant: -10),
            captionLabel.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 18),
            captionLabel.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -18)
        ])
    }

    private func makeArtworkImageView(
        item: THLTVTopShelfItem,
        renderSize: CGSize,
        cornerRadius: CGFloat
    ) -> UIImageView {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = cornerRadius
        imageView.layer.cornerCurve = .continuous
        imageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(
            for: item,
            size: renderSize,
            theme: theme
        )
        if let rawURL = item.imageURLString, !rawURL.isEmpty {
            THLTVTopShelfRemoteImageLoader.shared.loadImage(from: rawURL) { loaded in
                if let loaded = loaded {
                    imageView.image = loaded
                }
            }
        }
        return imageView
    }

    private func renderAppOriginalPreview(
        appDisplayName: String?,
        originalPreviewImageName: String?
    ) {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = theme.cardBackgroundColor
        container.layer.cornerRadius = 16
        container.layer.cornerCurve = .continuous
        container.layer.borderWidth = 1.5
        container.layer.borderColor = theme.accentColor.cgColor
        container.clipsToBounds = true
        shelfContentContainer.addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: shelfContentContainer.topAnchor, constant: 4),
            container.leadingAnchor.constraint(equalTo: shelfContentContainer.leadingAnchor, constant: 48),
            container.trailingAnchor.constraint(equalTo: shelfContentContainer.trailingAnchor, constant: -48),
            container.bottomAnchor.constraint(equalTo: shelfContentContainer.bottomAnchor, constant: -4)
        ])

        if let imageName = originalPreviewImageName, !imageName.isEmpty,
           let customImage = UIImage(named: imageName) {
            let previewImageView = UIImageView(image: customImage)
            previewImageView.translatesAutoresizingMaskIntoConstraints = false
            previewImageView.contentMode = .scaleAspectFill
            container.addSubview(previewImageView)
            NSLayoutConstraint.activate([
                previewImageView.topAnchor.constraint(equalTo: container.topAnchor),
                previewImageView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                previewImageView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                previewImageView.bottomAnchor.constraint(equalTo: container.bottomAnchor)
            ])
        }

        let badgeOverlay = UIView()
        badgeOverlay.translatesAutoresizingMaskIntoConstraints = false
        badgeOverlay.backgroundColor = theme.previewOverlayColor
        badgeOverlay.layer.cornerRadius = 14
        badgeOverlay.layer.cornerCurve = .continuous

        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 8

        let appTitle = (appDisplayName?.isEmpty == false) ? "\(appDisplayName!) " : ""
        let titleLabel = UILabel()
        titleLabel.text = "已选择「使用 \(appTitle)App 原版 Top Shelf」"
        titleLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)
        titleLabel.textColor = theme.artworkPrimaryTextColor

        let subtitleLabel = UILabel()
        subtitleLabel.text = "返回 Apple TV 主屏幕后，将显示宿主 App 原生内置静态 Top Shelf 或自定义原生内容"
        subtitleLabel.font = UIFont.systemFont(ofSize: 19, weight: .medium)
        subtitleLabel.textColor = theme.artworkSecondaryTextColor

        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(subtitleLabel)
        container.addSubview(badgeOverlay)
        badgeOverlay.addSubview(stack)

        NSLayoutConstraint.activate([
            badgeOverlay.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            badgeOverlay.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            badgeOverlay.leadingAnchor.constraint(greaterThanOrEqualTo: container.leadingAnchor, constant: 24),
            badgeOverlay.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -24),

            stack.topAnchor.constraint(equalTo: badgeOverlay.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: badgeOverlay.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: badgeOverlay.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: badgeOverlay.trailingAnchor, constant: -28)
        ])
    }

    private func addEmptyHint() {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "请在下方至少选择 1 个 Top Shelf 内容"
        label.font = UIFont.systemFont(ofSize: 24, weight: .medium)
        label.textColor = theme.secondaryTextColor
        shelfContentContainer.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: shelfContentContainer.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: shelfContentContainer.centerYAnchor)
        ])
    }
}
