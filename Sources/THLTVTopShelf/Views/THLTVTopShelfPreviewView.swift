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
        styleSummaryLabel.text = "\(style.displayName)\(shapeSuffix) · 已选 \(items.count) 项"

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
        outerCard.layer.cornerRadius = 24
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
        topMetaStack.spacing = 14
        topMetaStack.setContentCompressionResistancePriority(.required, for: .vertical)

        previewBadgeView.translatesAutoresizingMaskIntoConstraints = false
        previewBadgeView.backgroundColor = theme.accentColor
        previewBadgeView.layer.cornerRadius = 10
        previewBadgeView.layer.cornerCurve = .continuous
        previewBadgeView.setContentCompressionResistancePriority(.required, for: .vertical)

        previewBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        previewBadgeLabel.text = "APPLE TV 实时预览"
        previewBadgeLabel.font = UIFont.systemFont(ofSize: 15, weight: .heavy)
        previewBadgeLabel.textColor = theme.accentTextColor
        previewBadgeLabel.setContentCompressionResistancePriority(.required, for: .vertical)

        styleSummaryLabel.translatesAutoresizingMaskIntoConstraints = false
        styleSummaryLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        styleSummaryLabel.textColor = theme.secondaryTextColor
        styleSummaryLabel.setContentCompressionResistancePriority(.required, for: .vertical)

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

            previewBadgeLabel.topAnchor.constraint(equalTo: previewBadgeView.topAnchor, constant: 5),
            previewBadgeLabel.bottomAnchor.constraint(equalTo: previewBadgeView.bottomAnchor, constant: -5),
            previewBadgeLabel.leadingAnchor.constraint(equalTo: previewBadgeView.leadingAnchor, constant: 12),
            previewBadgeLabel.trailingAnchor.constraint(equalTo: previewBadgeView.trailingAnchor, constant: -12),

            topMetaStack.topAnchor.constraint(equalTo: outerCard.topAnchor, constant: 14),
            topMetaStack.leadingAnchor.constraint(equalTo: outerCard.leadingAnchor, constant: 22),
            topMetaStack.trailingAnchor.constraint(lessThanOrEqualTo: outerCard.trailingAnchor, constant: -22),
            topMetaStack.heightAnchor.constraint(equalToConstant: 32),

            screenFrameView.topAnchor.constraint(equalTo: topMetaStack.bottomAnchor, constant: 12),
            screenFrameView.leadingAnchor.constraint(equalTo: outerCard.leadingAnchor, constant: 22),
            screenFrameView.trailingAnchor.constraint(equalTo: outerCard.trailingAnchor, constant: -22),
            screenFrameView.bottomAnchor.constraint(equalTo: outerCard.bottomAnchor, constant: -16),

            shelfContentContainer.topAnchor.constraint(equalTo: screenFrameView.topAnchor, constant: 12),
            shelfContentContainer.leadingAnchor.constraint(equalTo: screenFrameView.leadingAnchor, constant: 22),
            shelfContentContainer.trailingAnchor.constraint(equalTo: screenFrameView.trailingAnchor, constant: -22),
            shelfContentContainer.bottomAnchor.constraint(equalTo: dockHintBar.topAnchor, constant: -10),

            dockHintBar.centerXAnchor.constraint(equalTo: screenFrameView.centerXAnchor),
            dockHintBar.widthAnchor.constraint(equalToConstant: 260),
            dockHintBar.heightAnchor.constraint(equalToConstant: 7),
            dockHintBar.bottomAnchor.constraint(equalTo: screenFrameView.bottomAnchor, constant: -8)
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
        headerLabel.font = UIFont.systemFont(ofSize: 19, weight: .bold)
        headerLabel.textColor = theme.primaryTextColor

        let rowStack = UIStackView()
        rowStack.translatesAutoresizingMaskIntoConstraints = false
        rowStack.axis = .horizontal
        rowStack.alignment = .center
        rowStack.spacing = 20

        shelfContentContainer.addSubview(headerLabel)
        shelfContentContainer.addSubview(rowStack)

        NSLayoutConstraint.activate([
            headerLabel.topAnchor.constraint(equalTo: shelfContentContainer.topAnchor),
            headerLabel.leadingAnchor.constraint(equalTo: shelfContentContainer.leadingAnchor),
            headerLabel.trailingAnchor.constraint(equalTo: shelfContentContainer.trailingAnchor),

            rowStack.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 10),
            rowStack.leadingAnchor.constraint(equalTo: shelfContentContainer.leadingAnchor),
            rowStack.bottomAnchor.constraint(equalTo: shelfContentContainer.bottomAnchor)
        ])

        let cardHeight: CGFloat = 140
        let cardWidth: CGFloat
        switch imageShape {
        case .hdtv:
            cardWidth = 280
        case .poster:
            cardWidth = 98
        case .square:
            cardWidth = 140
        }

        let visibleItems = Array(items.prefix(imageShape == .poster ? 9 : 6))
        for (idx, item) in visibleItems.enumerated() {
            let tile = makeArtworkImageView(
                item: item,
                imageShape: imageShape,
                renderSize: CGSize(width: cardWidth * 2, height: cardHeight * 2),
                cornerRadius: 12
            )
            if idx == 0 {
                tile.layer.borderWidth = 3.0
                tile.layer.borderColor = theme.focusedBorderColor.cgColor
            } else {
                tile.layer.borderWidth = 1.0
                tile.layer.borderColor = theme.borderColor.cgColor
            }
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
            imageShape: .hdtv,
            renderSize: CGSize(width: 1944, height: 608),
            cornerRadius: 16,
            preferFillForBundledBanner: true
        )
        banner.layer.borderWidth = 2.0
        banner.layer.borderColor = theme.focusedBorderColor.cgColor
        shelfContentContainer.addSubview(banner)

        // Match true Apple TV Inset Top Shelf aspect ratio (~2320:720) so vertical icons never clip
        NSLayoutConstraint.activate([
            banner.topAnchor.constraint(equalTo: shelfContentContainer.topAnchor, constant: 2),
            banner.bottomAnchor.constraint(equalTo: shelfContentContainer.bottomAnchor, constant: -2),
            banner.centerXAnchor.constraint(equalTo: shelfContentContainer.centerXAnchor),
            banner.widthAnchor.constraint(equalTo: banner.heightAnchor, multiplier: 2320.0 / 720.0),
            banner.widthAnchor.constraint(lessThanOrEqualTo: shelfContentContainer.widthAnchor, constant: -48)
        ])

        addCarouselPageDots(count: items.count, inside: banner)
    }

    private func renderCarouselPreview(items: [THLTVTopShelfItem]) {
        guard let hero = items.first else { return }
        let backdrop = makeArtworkImageView(
            item: hero,
            imageShape: .hdtv,
            renderSize: CGSize(width: 1920, height: 1080),
            cornerRadius: 16,
            preferFillForBundledBanner: true
        )
        shelfContentContainer.addSubview(backdrop)

        let overlay = UIView()
        overlay.translatesAutoresizingMaskIntoConstraints = false
        overlay.backgroundColor = theme.previewOverlayColor
        overlay.layer.cornerRadius = 14
        overlay.layer.cornerCurve = .continuous

        let captionStack = UIStackView()
        captionStack.translatesAutoresizingMaskIntoConstraints = false
        captionStack.axis = .vertical
        captionStack.spacing = 4

        let titleLabel = UILabel()
        titleLabel.text = hero.title
        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .heavy)
        titleLabel.textColor = theme.artworkPrimaryTextColor

        let subtitleLabel = UILabel()
        subtitleLabel.text = "\(hero.subtitle) · 共 \(items.count) 页全屏轮播"
        subtitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        subtitleLabel.textColor = theme.artworkSecondaryTextColor

        let actionPill = UIView()
        actionPill.translatesAutoresizingMaskIntoConstraints = false
        actionPill.backgroundColor = theme.accentColor
        actionPill.layer.cornerRadius = 14
        actionPill.layer.cornerCurve = .continuous

        let actionLabel = UILabel()
        actionLabel.translatesAutoresizingMaskIntoConstraints = false
        actionLabel.text = "立即打开"
        actionLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        actionLabel.textColor = theme.accentTextColor

        captionStack.addArrangedSubview(titleLabel)
        captionStack.addArrangedSubview(subtitleLabel)
        actionPill.addSubview(actionLabel)

        backdrop.addSubview(overlay)
        overlay.addSubview(captionStack)
        backdrop.addSubview(actionPill)

        NSLayoutConstraint.activate([
            backdrop.topAnchor.constraint(equalTo: shelfContentContainer.topAnchor),
            backdrop.leadingAnchor.constraint(equalTo: shelfContentContainer.leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: shelfContentContainer.trailingAnchor),
            backdrop.bottomAnchor.constraint(equalTo: shelfContentContainer.bottomAnchor),

            overlay.leadingAnchor.constraint(equalTo: backdrop.leadingAnchor, constant: 20),
            overlay.bottomAnchor.constraint(equalTo: backdrop.bottomAnchor, constant: -14),
            overlay.trailingAnchor.constraint(lessThanOrEqualTo: actionPill.leadingAnchor, constant: -16),

            captionStack.topAnchor.constraint(equalTo: overlay.topAnchor, constant: 10),
            captionStack.bottomAnchor.constraint(equalTo: overlay.bottomAnchor, constant: -10),
            captionStack.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 16),
            captionStack.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -16),

            actionPill.trailingAnchor.constraint(equalTo: backdrop.trailingAnchor, constant: -20),
            actionPill.bottomAnchor.constraint(equalTo: backdrop.bottomAnchor, constant: -18),
            actionLabel.topAnchor.constraint(equalTo: actionPill.topAnchor, constant: 8),
            actionLabel.bottomAnchor.constraint(equalTo: actionPill.bottomAnchor, constant: -8),
            actionLabel.leadingAnchor.constraint(equalTo: actionPill.leadingAnchor, constant: 16),
            actionLabel.trailingAnchor.constraint(equalTo: actionPill.trailingAnchor, constant: -16)
        ])
    }

    private func addCarouselPageDots(count: Int, inside container: UIView) {
        guard count > 1 else { return }
        let dotsStack = UIStackView()
        dotsStack.translatesAutoresizingMaskIntoConstraints = false
        dotsStack.axis = .horizontal
        dotsStack.spacing = 8

        let shown = min(count, 6)
        for index in 0..<shown {
            let dot = UIView()
            dot.translatesAutoresizingMaskIntoConstraints = false
            dot.layer.cornerRadius = 4
            dot.backgroundColor = (index == 0) ? theme.focusedBorderColor : theme.badgeBackgroundColor
            NSLayoutConstraint.activate([
                dot.widthAnchor.constraint(equalToConstant: index == 0 ? 18 : 8),
                dot.heightAnchor.constraint(equalToConstant: 8)
            ])
            dotsStack.addArrangedSubview(dot)
        }

        container.addSubview(dotsStack)
        NSLayoutConstraint.activate([
            dotsStack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            dotsStack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10)
        ])
    }

    private func makeArtworkImageView(
        item: THLTVTopShelfItem,
        imageShape: THLTVTopShelfImageShape,
        renderSize: CGSize,
        cornerRadius: CGFloat,
        preferFillForBundledBanner: Bool = false
    ) -> UIImageView {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.backgroundColor = theme.artworkBackdropColor
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = cornerRadius
        imageView.layer.cornerCurve = .continuous

        if let bundledName = item.bundledImageName, imageShape == .hdtv,
           let rawBundled = THLTVTopShelfResourceBundle.shared.image(named: bundledName) {
            imageView.contentMode = preferFillForBundledBanner ? .scaleAspectFill : .scaleAspectFit
            imageView.image = rawBundled
        } else {
            imageView.contentMode = .scaleAspectFill
            imageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(
                for: item,
                size: renderSize,
                theme: theme
            )
        }

        if let rawURL = item.imageURLString, !rawURL.isEmpty {
            THLTVTopShelfRemoteImageLoader.shared.loadImage(from: rawURL) { loaded in
                if let loaded = loaded {
                    imageView.contentMode = .scaleAspectFill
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
        container.backgroundColor = theme.artworkBackdropColor
        container.layer.cornerRadius = 16
        container.layer.cornerCurve = .continuous
        container.layer.borderWidth = 2.0
        container.layer.borderColor = theme.accentColor.cgColor
        container.clipsToBounds = true
        shelfContentContainer.addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: shelfContentContainer.topAnchor, constant: 2),
            container.bottomAnchor.constraint(equalTo: shelfContentContainer.bottomAnchor, constant: -2),
            container.centerXAnchor.constraint(equalTo: shelfContentContainer.centerXAnchor),
            container.widthAnchor.constraint(equalTo: container.heightAnchor, multiplier: 2320.0 / 720.0),
            container.widthAnchor.constraint(lessThanOrEqualTo: shelfContentContainer.widthAnchor, constant: -48)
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
        stack.spacing = 6

        let appTitle = (appDisplayName?.isEmpty == false) ? "\(appDisplayName!) " : ""
        let titleLabel = UILabel()
        titleLabel.text = "已选择「使用 \(appTitle)App 原版 Top Shelf」"
        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        titleLabel.textColor = theme.artworkPrimaryTextColor

        let subtitleLabel = UILabel()
        subtitleLabel.text = "保存后返回 Apple TV 桌面，将显示宿主 App 自带的原生静态或动态 Top Shelf"
        subtitleLabel.font = UIFont.systemFont(ofSize: 17, weight: .medium)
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

            stack.topAnchor.constraint(equalTo: badgeOverlay.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: badgeOverlay.bottomAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: badgeOverlay.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: badgeOverlay.trailingAnchor, constant: -24)
        ])
    }

    private func addEmptyHint() {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "请在下方至少选择 1 个 Top Shelf 内容"
        label.font = UIFont.systemFont(ofSize: 22, weight: .medium)
        label.textColor = theme.secondaryTextColor
        shelfContentContainer.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: shelfContentContainer.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: shelfContentContainer.centerYAnchor)
        ])
    }
}
