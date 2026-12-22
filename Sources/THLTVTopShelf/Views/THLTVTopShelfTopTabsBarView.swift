import UIKit

/// Top navigation bar featuring style/mode tabs and context-sensitive configuration chips.
public final class THLTVTopShelfTopTabsBarView: UIView {
    public var onTabSelected: ((THLTVTopShelfTab) -> Void)?
    public var onCarouselModeSelected: ((THLTVTopShelfCarouselMode) -> Void)?
    public var onImageShapeSelected: ((THLTVTopShelfImageShape) -> Void)?
    public var onToggleEntryAction: (() -> Void)?
    public var onToggleSectionGrouping: (() -> Void)?
    public var onOpenEntryConfig: (() -> Void)?
    public var onResetSelection: (() -> Void)?
    public var onAddRemoteImageURL: (() -> Void)?
    public var onAddRemoteVideoURL: (() -> Void)?
    public var onImportSampleVideo: (() -> Void)?
    public var onRestoreCustom: (() -> Void)?

    private let mainTabRow = UIStackView()
    private let subControlRow = UIStackView()
    private let infoLabel = UILabel()
    private let theme: THLTVTopShelfTheme

    private var mainTabButtons: [THLTVTopShelfTab: THLTVTopShelfOptionChipButton] = [:]

    public init(theme: THLTVTopShelfTheme) {
        self.theme = theme
        super.init(frame: .zero)
        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateState(
        activeTab: THLTVTopShelfTab,
        carouselMode: THLTVTopShelfCarouselMode,
        imageShape: THLTVTopShelfImageShape,
        sectionGroupingEnabled: Bool,
        entryEnabled: Bool,
        selectedCount: Int
    ) {
        for (tab, button) in mainTabButtons {
            button.setChipSelected(tab == activeTab)
        }
        rebuildSubControls(
            activeTab: activeTab,
            carouselMode: carouselMode,
            imageShape: imageShape,
            sectionGroupingEnabled: sectionGroupingEnabled,
            entryEnabled: entryEnabled,
            selectedCount: selectedCount
        )
    }

    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        backgroundColor = theme.transparentColor

        mainTabRow.translatesAutoresizingMaskIntoConstraints = false
        mainTabRow.axis = .horizontal
        mainTabRow.alignment = .center
        mainTabRow.spacing = THLTVTopShelfLayoutMetrics.topBarChipSpacing
        mainTabRow.clipsToBounds = false

        for tab in THLTVTopShelfTab.allCases {
            let button = THLTVTopShelfOptionChipButton(
                title: tab.title,
                symbolName: tab.symbolName,
                theme: theme
            )
            button.onSelect = { [weak self] in
                self?.onTabSelected?(tab)
            }
            mainTabButtons[tab] = button
            mainTabRow.addArrangedSubview(button)
        }

        subControlRow.translatesAutoresizingMaskIntoConstraints = false
        subControlRow.axis = .horizontal
        subControlRow.alignment = .center
        subControlRow.spacing = 12
        subControlRow.clipsToBounds = false

        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        infoLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        infoLabel.textColor = theme.secondaryTextColor
        infoLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        addSubview(mainTabRow)
        addSubview(subControlRow)
        addSubview(infoLabel)

        let insets = THLTVTopShelfLayoutMetrics.topBarRowInsets
        NSLayoutConstraint.activate([
            mainTabRow.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            mainTabRow.leadingAnchor.constraint(equalTo: leadingAnchor, constant: insets.left),
            mainTabRow.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -insets.right),

            subControlRow.topAnchor.constraint(equalTo: mainTabRow.bottomAnchor, constant: 10),
            subControlRow.leadingAnchor.constraint(equalTo: leadingAnchor, constant: insets.left),
            subControlRow.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),

            infoLabel.centerYAnchor.constraint(equalTo: subControlRow.centerYAnchor),
            infoLabel.leadingAnchor.constraint(greaterThanOrEqualTo: subControlRow.trailingAnchor, constant: 24),
            infoLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -insets.right)
        ])
    }

    private func rebuildSubControls(
        activeTab: THLTVTopShelfTab,
        carouselMode: THLTVTopShelfCarouselMode,
        imageShape: THLTVTopShelfImageShape,
        sectionGroupingEnabled: Bool,
        entryEnabled: Bool,
        selectedCount: Int
    ) {
        for view in subControlRow.arrangedSubviews {
            subControlRow.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        switch activeTab {
        case .carousel:
            for mode in THLTVTopShelfCarouselMode.allCases {
                let chip = THLTVTopShelfOptionChipButton(title: chipTitle(for: mode), theme: theme)
                chip.setChipSelected(carouselMode == mode)
                chip.onSelect = { [weak self] in
                    self?.onCarouselModeSelected?(mode)
                }
                subControlRow.addArrangedSubview(chip)
            }
            addEntryConfigButton(entryEnabled: entryEnabled, label: "改标题与跳转")
            addResetButton(selectedCount: selectedCount)
            infoLabel.text = "全屏轮播：16:9 整屏左右切换（已选 \(selectedCount) 项）"

        case .inset:
            let entryChip = THLTVTopShelfOptionChipButton(
                title: entryEnabled ? "卡片点击跳转：开启" : "卡片点击跳转：默认",
                symbolName: "link",
                theme: theme
            )
            entryChip.setChipSelected(entryEnabled)
            entryChip.onSelect = { [weak self] in
                self?.onToggleEntryAction?()
            }
            subControlRow.addArrangedSubview(entryChip)
            addEntryConfigButton(entryEnabled: entryEnabled, label: "改卡片标题与跳转")
            addResetButton(selectedCount: selectedCount)
            infoLabel.text = "卡片轮播：居中圆角大卡片左右切换（已选 \(selectedCount) 项）"

        case .sectioned:
            for shape in THLTVTopShelfImageShape.allCases {
                let chip = THLTVTopShelfOptionChipButton(title: shape.displayName, theme: theme)
                chip.setChipSelected(imageShape == shape)
                chip.onSelect = { [weak self] in
                    self?.onImageShapeSelected?(shape)
                }
                subControlRow.addArrangedSubview(chip)
            }
            let groupChip = THLTVTopShelfOptionChipButton(
                title: sectionGroupingEnabled ? "按分类分栏" : "合并单栏",
                symbolName: "rectangle.split.3x1",
                theme: theme
            )
            groupChip.setChipSelected(sectionGroupingEnabled)
            groupChip.onSelect = { [weak self] in
                self?.onToggleSectionGrouping?()
            }
            subControlRow.addArrangedSubview(groupChip)
            addEntryConfigButton(entryEnabled: entryEnabled, label: "改栏目名与跳转")
            addResetButton(selectedCount: selectedCount)
            infoLabel.text = "分栏轮播：多栏横向小卡切换（已选 \(selectedCount) 项）"

        case .upload:
            let imgBtn = THLTVTopShelfOptionChipButton(
                title: "填图片链接",
                symbolName: "photo.badge.plus",
                theme: theme,
                isProminent: true
            )
            imgBtn.onSelect = { [weak self] in
                self?.onAddRemoteImageURL?()
            }
            let vidBtn = THLTVTopShelfOptionChipButton(
                title: "填视频链接",
                symbolName: "video.badge.plus",
                theme: theme,
                isProminent: true
            )
            vidBtn.onSelect = { [weak self] in
                self?.onAddRemoteVideoURL?()
            }
            let sampleBtn = THLTVTopShelfOptionChipButton(
                title: "试用内置动态视频",
                symbolName: "sparkles",
                theme: theme
            )
            sampleBtn.onSelect = { [weak self] in
                self?.onImportSampleVideo?()
            }
            subControlRow.addArrangedSubview(imgBtn)
            subControlRow.addArrangedSubview(vidBtn)
            subControlRow.addArrangedSubview(sampleBtn)
            infoLabel.text = "手机扫码传照片，或直接填入图片 / 视频链接"

        case .appOriginal:
            let restoreBtn = THLTVTopShelfOptionChipButton(
                title: "重新启用自定义样式",
                symbolName: "arrow.uturn.backward.circle.fill",
                theme: theme,
                isProminent: true
            )
            restoreBtn.onSelect = { [weak self] in
                self?.onRestoreCustom?()
            }
            subControlRow.addArrangedSubview(restoreBtn)
            infoLabel.text = "桌面效果：已恢复 App 自带默认样式，不使用自定义图库"
        }
    }

    private func chipTitle(for mode: THLTVTopShelfCarouselMode) -> String {
        switch mode {
        case .pure:
            return "无按钮纯图"
        case .actions:
            return "带操作按钮"
        case .details:
            return "带简介详情"
        }
    }

    private func addEntryConfigButton(entryEnabled: Bool, label: String) {
        let configChip = THLTVTopShelfOptionChipButton(
            title: entryEnabled ? "\(label)（已改）" : label,
            symbolName: "slider.horizontal.3",
            theme: theme,
            isProminent: true
        )
        configChip.onSelect = { [weak self] in
            self?.onOpenEntryConfig?()
        }
        subControlRow.addArrangedSubview(configChip)
    }

    private func addResetButton(selectedCount: Int) {
        guard selectedCount > 1 else { return }
        let resetChip = THLTVTopShelfOptionChipButton(
            title: "只留首张",
            symbolName: "arrow.counterclockwise",
            theme: theme
        )
        resetChip.onSelect = { [weak self] in
            self?.onResetSelection?()
        }
        subControlRow.addArrangedSubview(resetChip)
    }
}
