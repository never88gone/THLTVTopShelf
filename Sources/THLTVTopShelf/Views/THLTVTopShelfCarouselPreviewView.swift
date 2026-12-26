import UIKit

/// Live animated preview stage illustrating the three carousel presentation modes
/// ("全屏切换", "卡片切换", and "分栏切换") inside the Top Shelf configurator.
public final class THLTVTopShelfCarouselPreviewView: UIView {
    private let stageContainer = UIView()
    private let badgePillView = UIView()
    private let badgePillLabel = UILabel()
    private let pagerStack = UIStackView()
    private let stageContentView = UIView()

    private let theme: THLTVTopShelfTheme
    private var items: [THLTVTopShelfItem] = []
    private var currentStyle: THLTVTopShelfStyle = .carousel
    private var currentCarouselMode: THLTVTopShelfCarouselMode = .pure
    private var currentImageShape: THLTVTopShelfImageShape = .hdtv
    private var currentSectionTitle: String = "精选推荐"
    private var sectionGroupingEnabled: Bool = false
    private var entryConfig: THLTVTopShelfEntryConfig = THLTVTopShelfEntryConfig()
    private var resolveLocalURL: ((THLTVTopShelfItem) -> URL?)?

    private var activeIndex: Int = 0
    private var activeImageTasks: [URLSessionDataTask] = []
    private var autoPlayTimer: Timer?
    private var renderGeneration: Int = 0

    public init(theme: THLTVTopShelfTheme) {
        self.theme = theme
        super.init(frame: .zero)
        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        autoPlayTimer?.invalidate()
        cancelImageTasks()
    }

    /// Updates the preview stage with the current selection, style, and layout configuration.
    public func updatePreview(
        style: THLTVTopShelfStyle,
        carouselMode: THLTVTopShelfCarouselMode,
        imageShape: THLTVTopShelfImageShape,
        sectionTitle: String,
        sectionGroupingEnabled: Bool,
        entryConfig: THLTVTopShelfEntryConfig,
        items: [THLTVTopShelfItem],
        localImageResolver: @escaping (THLTVTopShelfItem) -> URL?
    ) {
        let countChanged = (self.items.map(\.id) != items.map(\.id))
        let styleChanged = (self.currentStyle != style)

        self.currentStyle = style
        self.currentCarouselMode = carouselMode
        self.currentImageShape = imageShape
        self.currentSectionTitle = sectionTitle
        self.sectionGroupingEnabled = sectionGroupingEnabled
        self.entryConfig = entryConfig
        self.items = items
        self.resolveLocalURL = localImageResolver

        if items.isEmpty {
            activeIndex = 0
        } else if countChanged || activeIndex >= items.count {
            activeIndex = styleChanged ? 0 : max(0, items.count - 1)
        }

        renderStage(animated: false)
        restartTimerIfNeeded()
    }

    /// Advances the preview carousel to the next item.
    public func advanceNext(animated: Bool = true) {
        guard items.count > 1 else { return }
        activeIndex = (activeIndex + 1) % items.count
        renderStage(animated: animated)
    }

    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        backgroundColor = theme.transparentColor

        stageContainer.translatesAutoresizingMaskIntoConstraints = false
        stageContainer.backgroundColor = theme.previewContainerBackgroundColor
        stageContainer.layer.cornerRadius = 10
        stageContainer.layer.cornerCurve = .continuous
        stageContainer.layer.borderWidth = 1.5
        stageContainer.layer.borderColor = theme.accentColor.withAlphaComponent(0.42).cgColor
        stageContainer.clipsToBounds = true

        stageContentView.translatesAutoresizingMaskIntoConstraints = false
        stageContentView.backgroundColor = theme.transparentColor

        badgePillView.translatesAutoresizingMaskIntoConstraints = false
        badgePillView.backgroundColor = theme.previewOverlayColor
        badgePillView.layer.cornerRadius = 6
        badgePillView.layer.cornerCurve = .continuous
        badgePillView.layer.borderWidth = 1
        badgePillView.layer.borderColor = theme.accentColor.withAlphaComponent(0.65).cgColor

        badgePillLabel.translatesAutoresizingMaskIntoConstraints = false
        badgePillLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        badgePillLabel.textColor = theme.artworkPrimaryTextColor

        pagerStack.translatesAutoresizingMaskIntoConstraints = false
        pagerStack.axis = .horizontal
        pagerStack.alignment = .center
        pagerStack.spacing = 6

        addSubview(stageContainer)
        stageContainer.addSubview(stageContentView)
        stageContainer.addSubview(badgePillView)
        badgePillView.addSubview(badgePillLabel)
        stageContainer.addSubview(pagerStack)

        let hInset = THLTVTopShelfLayoutMetrics.pageHorizontalInset
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 184),
            stageContainer.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            stageContainer.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
            stageContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: hInset),
            stageContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -hInset),
            stageContentView.topAnchor.constraint(equalTo: stageContainer.topAnchor),
            stageContentView.bottomAnchor.constraint(equalTo: stageContainer.bottomAnchor),
            stageContentView.leadingAnchor.constraint(equalTo: stageContainer.leadingAnchor),
            stageContentView.trailingAnchor.constraint(equalTo: stageContainer.trailingAnchor),
            badgePillView.topAnchor.constraint(equalTo: stageContainer.topAnchor, constant: 10),
            badgePillView.leadingAnchor.constraint(equalTo: stageContainer.leadingAnchor, constant: 14),
            badgePillLabel.topAnchor.constraint(equalTo: badgePillView.topAnchor, constant: 4),
            badgePillLabel.bottomAnchor.constraint(equalTo: badgePillView.bottomAnchor, constant: -4),
            badgePillLabel.leadingAnchor.constraint(equalTo: badgePillView.leadingAnchor, constant: 12),
            badgePillLabel.trailingAnchor.constraint(equalTo: badgePillView.trailingAnchor, constant: -12),
            pagerStack.topAnchor.constraint(equalTo: stageContainer.topAnchor, constant: 14),
            pagerStack.trailingAnchor.constraint(equalTo: stageContainer.trailingAnchor, constant: -16)
        ])
    }

    private func restartTimerIfNeeded() {
        autoPlayTimer?.invalidate()
        autoPlayTimer = nil
        guard !isHidden, items.count > 1 else { return }
        autoPlayTimer = Timer.scheduledTimer(withTimeInterval: 3.2, repeats: true) { [weak self] _ in
            self?.advanceNext(animated: true)
        }
    }

    private func cancelImageTasks() {
        activeImageTasks.forEach { $0.cancel() }
        activeImageTasks.removeAll()
    }

    private func renderStage(animated: Bool) {
        cancelImageTasks()
        renderGeneration += 1
        let generation = renderGeneration
        updateHeaderBadges()

        let rebuildBlock = {
            self.stageContentView.subviews.forEach { $0.removeFromSuperview() }
            switch self.currentStyle {
            case .carousel, .appOriginal:
                self.buildFullscreenStage(generation: generation)
            case .inset:
                self.buildInsetCardsStage(generation: generation)
            case .sectioned:
                self.buildSectionedColumnsStage(generation: generation)
            }
        }
        if animated {
            UIView.transition(
                with: stageContentView,
                duration: 0.35,
                options: [.transitionCrossDissolve, .allowUserInteraction],
                animations: rebuildBlock
            )
        } else {
            rebuildBlock()
        }
    }

    private func updateHeaderBadges() {
        let count = max(1, items.count)
        let pos = items.isEmpty ? 1 : (activeIndex + 1)
        switch currentStyle {
        case .carousel:
            badgePillLabel.text = "桌面预览 · 全屏切换 (\(pos)/\(count))"
        case .inset:
            badgePillLabel.text = "桌面预览 · 卡片切换 (\(pos)/\(count))"
        case .sectioned:
            let mode = sectionGroupingEnabled ? "按分类分栏" : "单栏横排"
            badgePillLabel.text = "桌面预览 · 分栏切换 · \(mode) (\(count) 项)"
        case .appOriginal:
            badgePillLabel.text = "桌面预览 · 默认样式"
        }

        pagerStack.arrangedSubviews.forEach {
            pagerStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        guard items.count > 1 else { return }
        let maxDots = min(items.count, 8)
        for idx in 0..<maxDots {
            let dot = UIView()
            dot.translatesAutoresizingMaskIntoConstraints = false
            let isCurrent = (idx == activeIndex % maxDots)
            dot.backgroundColor = isCurrent ? theme.accentColor : theme.artworkSecondaryTextColor.withAlphaComponent(0.38)
            dot.layer.cornerRadius = 2
            dot.widthAnchor.constraint(equalToConstant: isCurrent ? 22 : 8).isActive = true
            dot.heightAnchor.constraint(equalToConstant: 6).isActive = true
            pagerStack.addArrangedSubview(dot)
        }
    }

    private func buildFullscreenStage(generation: Int) {
        guard !items.isEmpty else { return }
        let item = items[activeIndex % items.count]
        let backdropView = UIImageView()
        backdropView.translatesAutoresizingMaskIntoConstraints = false
        backdropView.contentMode = .scaleAspectFill
        backdropView.clipsToBounds = true
        backdropView.alpha = 0.28

        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = (currentStyle == .carousel) ? .scaleAspectFit : .scaleAspectFill
        imageView.clipsToBounds = true

        stageContentView.addSubview(backdropView)
        stageContentView.addSubview(imageView)
        NSLayoutConstraint.activate([
            backdropView.topAnchor.constraint(equalTo: stageContentView.topAnchor),
            backdropView.bottomAnchor.constraint(equalTo: stageContentView.bottomAnchor),
            backdropView.leadingAnchor.constraint(equalTo: stageContentView.leadingAnchor),
            backdropView.trailingAnchor.constraint(equalTo: stageContentView.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: stageContentView.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: stageContentView.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: stageContentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: stageContentView.trailingAnchor)
        ])
        loadArtwork(for: item, into: backdropView, size: CGSize(width: 1280, height: 720), generation: generation)
        loadArtwork(for: item, into: imageView, size: CGSize(width: 1280, height: 720), generation: generation)
        guard currentCarouselMode != .pure else { return }

        let overlay = UIView()
        overlay.translatesAutoresizingMaskIntoConstraints = false
        overlay.backgroundColor = theme.previewOverlayColor
        stageContentView.addSubview(overlay)

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        let customT = entryConfig.customTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        titleLabel.text = (entryConfig.enabled && !customT.isEmpty) ? customT : item.title
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .heavy)
        titleLabel.textColor = theme.artworkPrimaryTextColor

        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        let customS = entryConfig.customSubtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        subtitleLabel.text = (entryConfig.enabled && !customS.isEmpty) ? customS : item.subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        subtitleLabel.textColor = theme.artworkSecondaryTextColor
        subtitleLabel.isHidden = (currentCarouselMode != .details)

        let btnStack = UIStackView(arrangedSubviews: [
            makeMiniActionChip(title: "▶ 播放", primary: true),
            makeMiniActionChip(title: "更多信息", primary: false)
        ])
        btnStack.translatesAutoresizingMaskIntoConstraints = false
        btnStack.axis = .horizontal
        btnStack.spacing = 10

        overlay.addSubview(titleLabel)
        overlay.addSubview(subtitleLabel)
        overlay.addSubview(btnStack)

        NSLayoutConstraint.activate([
            overlay.leadingAnchor.constraint(equalTo: stageContentView.leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: stageContentView.trailingAnchor),
            overlay.bottomAnchor.constraint(equalTo: stageContentView.bottomAnchor),
            overlay.heightAnchor.constraint(equalToConstant: currentCarouselMode == .details ? 116 : 86),
            btnStack.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -24),
            btnStack.bottomAnchor.constraint(equalTo: overlay.bottomAnchor, constant: -18),
            titleLabel.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: btnStack.leadingAnchor, constant: -20),
            titleLabel.bottomAnchor.constraint(
                equalTo: currentCarouselMode == .details ? subtitleLabel.topAnchor : overlay.bottomAnchor,
                constant: currentCarouselMode == .details ? -4 : -22
            ),
            subtitleLabel.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: btnStack.leadingAnchor, constant: -20),
            subtitleLabel.bottomAnchor.constraint(equalTo: overlay.bottomAnchor, constant: -18)
        ])
    }

    private func buildInsetCardsStage(generation: Int) {
        guard !items.isEmpty else { return }
        let centerItem = items[activeIndex % items.count]
        let prevItem = items.count > 1 ? items[(activeIndex - 1 + items.count) % items.count] : nil
        let nextItem = items.count > 1 ? items[(activeIndex + 1) % items.count] : nil

        let centerCard = makeFramedPreviewCard(cornerRadius: 10, highlighted: true)
        let leftCard = makeFramedPreviewCard(cornerRadius: 8, highlighted: false)
        let rightCard = makeFramedPreviewCard(cornerRadius: 8, highlighted: false)
        leftCard.isHidden = (prevItem == nil)
        rightCard.isHidden = (nextItem == nil)
        leftCard.alpha = 0.65
        rightCard.alpha = 0.65
        [leftCard, rightCard, centerCard].forEach { stageContentView.addSubview($0) }

        let centerWidth: CGFloat = (items.count <= 1) ? 520 : 440
        NSLayoutConstraint.activate([
            centerCard.centerXAnchor.constraint(equalTo: stageContentView.centerXAnchor),
            centerCard.centerYAnchor.constraint(equalTo: stageContentView.centerYAnchor, constant: 10),
            centerCard.heightAnchor.constraint(equalToConstant: 132),
            centerCard.widthAnchor.constraint(equalToConstant: centerWidth),
            leftCard.centerYAnchor.constraint(equalTo: centerCard.centerYAnchor),
            leftCard.trailingAnchor.constraint(equalTo: centerCard.leadingAnchor, constant: -26),
            leftCard.heightAnchor.constraint(equalToConstant: 108),
            leftCard.widthAnchor.constraint(equalToConstant: 360),
            rightCard.centerYAnchor.constraint(equalTo: centerCard.centerYAnchor),
            rightCard.leadingAnchor.constraint(equalTo: centerCard.trailingAnchor, constant: 26),
            rightCard.heightAnchor.constraint(equalToConstant: 108),
            rightCard.widthAnchor.constraint(equalToConstant: 360)
        ])

        if let img = centerCard.subviews.compactMap({ $0 as? UIImageView }).first {
            loadArtwork(for: centerItem, into: img, size: CGSize(width: 960, height: 300), generation: generation)
        }
        if let prevItem, let img = leftCard.subviews.compactMap({ $0 as? UIImageView }).first {
            loadArtwork(for: prevItem, into: img, size: CGSize(width: 720, height: 225), generation: generation)
        }
        if let nextItem, let img = rightCard.subviews.compactMap({ $0 as? UIImageView }).first {
            loadArtwork(for: nextItem, into: img, size: CGSize(width: 720, height: 225), generation: generation)
        }
    }

    private func buildSectionedColumnsStage(generation: Int) {
        guard !items.isEmpty else { return }

        let groupRow = UIStackView()
        groupRow.translatesAutoresizingMaskIntoConstraints = false
        groupRow.axis = .horizontal
        groupRow.alignment = .center
        groupRow.spacing = 10

        let activeCategory = items[activeIndex % items.count].category
        let categoryNames: [String]
        if sectionGroupingEnabled {
            var seen = Set<String>()
            let unique = items.map(\.category).filter { !$0.isEmpty && seen.insert($0).inserted }
            categoryNames = unique.count > 1 ? Array(unique.prefix(4)) : [currentSectionTitle]
        } else {
            categoryNames = [currentSectionTitle]
        }

        for name in categoryNames {
            let active = (categoryNames.count == 1) || (name == activeCategory)
            let pill = UILabel()
            pill.font = UIFont.systemFont(ofSize: 15, weight: .bold)
            pill.text = "  \(name)  "
            pill.textColor = active ? theme.accentTextColor : theme.secondaryTextColor
            pill.backgroundColor = active ? theme.accentColor : theme.chipBackgroundColor
            pill.layer.cornerRadius = 6
            pill.layer.masksToBounds = true
            pill.heightAnchor.constraint(equalToConstant: 26).isActive = true
            groupRow.addArrangedSubview(pill)
        }

        let cardsRow = UIStackView()
        cardsRow.translatesAutoresizingMaskIntoConstraints = false
        cardsRow.axis = .horizontal
        cardsRow.alignment = .center
        cardsRow.spacing = 18

        let visibleItems = Array(items.prefix(6))
        let cardSize = previewSectionedCardSize(for: currentImageShape)
        for (idx, item) in visibleItems.enumerated() {
            let isCurrent = (idx == (activeIndex % visibleItems.count))
            let card = makeFramedPreviewCard(cornerRadius: 7, highlighted: isCurrent)
            card.widthAnchor.constraint(equalToConstant: cardSize.width).isActive = true
            card.heightAnchor.constraint(equalToConstant: cardSize.height).isActive = true
            if isCurrent { card.transform = CGAffineTransform(scaleX: 1.06, y: 1.06) }
            if let img = card.subviews.compactMap({ $0 as? UIImageView }).first {
                loadArtwork(for: item, into: img, size: CGSize(width: 640, height: 360), generation: generation)
            }
            cardsRow.addArrangedSubview(card)
        }

        stageContentView.addSubview(groupRow)
        stageContentView.addSubview(cardsRow)
        NSLayoutConstraint.activate([
            groupRow.topAnchor.constraint(equalTo: stageContentView.topAnchor, constant: 10),
            groupRow.centerXAnchor.constraint(equalTo: stageContentView.centerXAnchor),
            cardsRow.topAnchor.constraint(equalTo: groupRow.bottomAnchor, constant: 10),
            cardsRow.centerXAnchor.constraint(equalTo: stageContentView.centerXAnchor),
            cardsRow.bottomAnchor.constraint(lessThanOrEqualTo: stageContentView.bottomAnchor, constant: -10)
        ])
    }

    private func previewSectionedCardSize(for shape: THLTVTopShelfImageShape) -> CGSize {
        switch shape {
        case .hdtv: return CGSize(width: 212, height: 118)
        case .poster: return CGSize(width: 82, height: 122)
        case .square: return CGSize(width: 120, height: 120)
        }
    }

    private func makeFramedPreviewCard(cornerRadius: CGFloat, highlighted: Bool) -> UIView {
        let box = UIView()
        box.translatesAutoresizingMaskIntoConstraints = false
        box.backgroundColor = theme.cardBackgroundColor
        box.layer.cornerRadius = cornerRadius
        box.layer.cornerCurve = .continuous
        box.layer.borderWidth = highlighted ? 2.5 : 1.0
        box.layer.borderColor = (highlighted ? theme.focusedBorderColor : theme.borderColor).cgColor
        box.clipsToBounds = true

        let imgView = UIImageView()
        imgView.translatesAutoresizingMaskIntoConstraints = false
        imgView.contentMode = .scaleAspectFill
        imgView.clipsToBounds = true
        box.addSubview(imgView)
        NSLayoutConstraint.activate([
            imgView.topAnchor.constraint(equalTo: box.topAnchor),
            imgView.bottomAnchor.constraint(equalTo: box.bottomAnchor),
            imgView.leadingAnchor.constraint(equalTo: box.leadingAnchor),
            imgView.trailingAnchor.constraint(equalTo: box.trailingAnchor)
        ])
        return box
    }

    private func makeMiniActionChip(title: String, primary: Bool) -> UIView {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = title
        label.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        label.textColor = primary ? theme.buttonFocusedTextColor : theme.artworkPrimaryTextColor

        let chip = UIView()
        chip.translatesAutoresizingMaskIntoConstraints = false
        chip.backgroundColor = primary ? theme.buttonFocusedBackgroundColor : theme.chipBackgroundColor
        chip.layer.cornerRadius = 14
        chip.layer.cornerCurve = .continuous
        chip.layer.borderWidth = 1
        chip.layer.borderColor = theme.borderColor.cgColor
        chip.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: chip.topAnchor, constant: 6),
            label.bottomAnchor.constraint(equalTo: chip.bottomAnchor, constant: -6),
            label.leadingAnchor.constraint(equalTo: chip.leadingAnchor, constant: 14),
            label.trailingAnchor.constraint(equalTo: chip.trailingAnchor, constant: -14)
        ])
        return chip
    }

    private func loadArtwork(for item: THLTVTopShelfItem, into imageView: UIImageView, size: CGSize, generation: Int) {
        if let localURL = resolveLocalURL?(item), let localImg = UIImage(contentsOfFile: localURL.path) {
            imageView.image = localImg
            return
        }
        if let bundled = item.bundledImageName {
            if currentStyle == .carousel, bundled.hasPrefix("ts_"),
               let fullImg = THLTVTopShelfResourceBundle.shared.image(named: "ts_full_" + bundled.dropFirst(3)) {
                imageView.image = fullImg
                return
            }
            if let img = THLTVTopShelfResourceBundle.shared.image(named: bundled) {
                imageView.image = img
                return
            }
        }
        if let rawURL = item.imageURLString, !rawURL.isEmpty {
            imageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(for: item, size: size, theme: theme)
            if let task = THLTVTopShelfRemoteImageLoader.shared.loadImage(from: rawURL, completion: { [weak self, weak imageView] loaded in
                guard let self, self.renderGeneration == generation, let loaded else { return }
                imageView?.image = loaded
            }) {
                activeImageTasks.append(task)
            }
            return
        }
        imageView.image = THLTVTopShelfArtworkRenderer.shared.renderImage(for: item, size: size, theme: theme)
    }
}
