import UIKit

/// Full-featured tvOS Top Shelf configurator and picker view controller.
public final class THLTVTopShelfViewController: UIViewController {
    private let viewModel: THLTVTopShelfPickerViewModel
    private let theme: THLTVTopShelfTheme

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let headerBar: THLTVTopShelfHeaderBarView
    private let previewView: THLTVTopShelfPreviewView
    private let controlPanel: THLTVTopShelfControlPanelView

    private let presetsHeader: THLTVTopShelfSectionHeaderView
    private let presetsCarousel: THLTVTopShelfHorizontalCarouselView

    private let itemsHeader: THLTVTopShelfSectionHeaderView
    private let categoryCarousel: THLTVTopShelfHorizontalCarouselView
    private let itemsCarousel: THLTVTopShelfHorizontalCarouselView

    private let styles = THLTVTopShelfStyle.allCases
    private let shapes = THLTVTopShelfImageShape.allCases

    public init(configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()) {
        self.viewModel = THLTVTopShelfPickerViewModel(configuration: configuration)
        self.theme = configuration.theme

        var resetClosure: (() -> Void)?
        var saveClosure: (() -> Void)?

        self.headerBar = THLTVTopShelfHeaderBarView(
            title: configuration.pageTitle,
            subtitle: configuration.pageSubtitle,
            theme: configuration.theme,
            onReset: { resetClosure?() },
            onSave: { saveClosure?() }
        )
        self.previewView = THLTVTopShelfPreviewView(theme: configuration.theme)
        self.controlPanel = THLTVTopShelfControlPanelView(theme: configuration.theme)

        self.presetsHeader = THLTVTopShelfSectionHeaderView(
            title: "内置推荐方案",
            detail: "一键套用预设风格与精选内容",
            theme: configuration.theme
        )
        self.presetsCarousel = THLTVTopShelfHorizontalCarouselView(
            itemSize: THLTVTopShelfLayoutMetrics.presetCardSize,
            theme: configuration.theme
        )

        self.itemsHeader = THLTVTopShelfSectionHeaderView(
            title: "展示内容",
            detail: nil,
            theme: configuration.theme
        )
        self.categoryCarousel = THLTVTopShelfHorizontalCarouselView(
            itemSize: THLTVTopShelfLayoutMetrics.categoryPillSize,
            edgeInsets: THLTVTopShelfLayoutMetrics.pillListEdgeInsets,
            interItemSpacing: THLTVTopShelfLayoutMetrics.pillInterItemSpacing,
            theme: configuration.theme
        )
        self.itemsCarousel = THLTVTopShelfHorizontalCarouselView(
            itemSize: THLTVTopShelfLayoutMetrics.itemCardSize(for: .hdtv),
            theme: configuration.theme
        )

        super.init(nibName: nil, bundle: nil)

        resetClosure = { [weak self] in
            self?.viewModel.resetToDefault()
        }
        saveClosure = { [weak self] in
            self?.viewModel.saveSelection()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        setupLayout()
        configureCarousels()
        bindViewModel()
        refreshUI()
    }

    private func setupAppearance() {
        view.backgroundColor = theme.backgroundColor
        scrollView.backgroundColor = theme.transparentColor
        scrollView.clipsToBounds = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInset = UIEdgeInsets(
            top: 0,
            left: 0,
            bottom: THLTVTopShelfLayoutMetrics.pageBottomInset,
            right: 0
        )

        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = THLTVTopShelfLayoutMetrics.sectionSpacing
        contentStack.clipsToBounds = false
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        contentStack.addArrangedSubview(headerBar)
        contentStack.addArrangedSubview(previewView)
        contentStack.addArrangedSubview(controlPanel)

        if !viewModel.presets.isEmpty {
            contentStack.addArrangedSubview(presetsHeader)
            contentStack.addArrangedSubview(presetsCarousel)
        }

        contentStack.addArrangedSubview(itemsHeader)
        if viewModel.categories.count > 1 {
            contentStack.addArrangedSubview(categoryCarousel)
        }
        contentStack.addArrangedSubview(itemsCarousel)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }

    private func configureCarousels() {
        for pillCarousel in [controlPanel.styleCarousel, controlPanel.shapeCarousel, categoryCarousel] {
            pillCarousel.collectionView.register(
                THLTVTopShelfPillChipCell.self,
                forCellWithReuseIdentifier: THLTVTopShelfPillChipCell.reuseIdentifier
            )
            pillCarousel.collectionView.dataSource = self
            pillCarousel.collectionView.delegate = self
        }

        presetsCarousel.collectionView.register(
            THLTVTopShelfOptionCardCell.self,
            forCellWithReuseIdentifier: THLTVTopShelfOptionCardCell.reuseIdentifier
        )
        presetsCarousel.collectionView.dataSource = self
        presetsCarousel.collectionView.delegate = self

        itemsCarousel.collectionView.register(
            THLTVTopShelfItemCardCell.self,
            forCellWithReuseIdentifier: THLTVTopShelfItemCardCell.reuseIdentifier
        )
        itemsCarousel.collectionView.dataSource = self
        itemsCarousel.collectionView.delegate = self
    }

    private func bindViewModel() {
        viewModel.onStateChanged = { [weak self] in
            self?.refreshUI()
        }
        viewModel.onStatusMessage = { [weak self] message in
            self?.headerBar.showStatusMessage(message)
        }
    }

    private func refreshUI() {
        headerBar.updateSaveState(hasUnsavedChanges: viewModel.hasUnsavedChanges)

        previewView.updatePreview(
            style: viewModel.selectedStyle,
            imageShape: viewModel.selectedImageShape,
            sectionTitle: viewModel.sectionTitle,
            items: viewModel.selectedItems,
            appDisplayName: viewModel.configuration.appDisplayName,
            originalPreviewImageName: viewModel.configuration.originalTopShelfPreviewImageName
        )

        let shapeHint: String
        if viewModel.selectedStyle == .appOriginal {
            shapeHint = "当前为 App 原版模式"
        } else if viewModel.selectedStyle.supportsCustomImageShape {
            shapeHint = "当前：\(viewModel.selectedImageShape.displayName)"
        } else {
            shapeHint = "仅卡片分组模式可调"
        }
        controlPanel.updateShapeHint(shapeHint)

        let itemDetail: String
        if viewModel.selectedStyle == .appOriginal {
            itemDetail = "当前使用 App 原版 Top Shelf（点击任意卡片可切回自定义内容）"
        } else {
            itemDetail = "已选 \(viewModel.selectedItems.count) / \(viewModel.configuration.maxSelectedItems) 项（点击卡片可勾选或取消）"
        }
        itemsHeader.configure(title: "展示内容", detail: itemDetail, theme: theme)

        let activeShape: THLTVTopShelfImageShape = viewModel.selectedStyle.supportsCustomImageShape
            ? viewModel.selectedImageShape
            : .hdtv
        itemsCarousel.updateItemSize(THLTVTopShelfLayoutMetrics.itemCardSize(for: activeShape))

        controlPanel.reloadData()
        presetsCarousel.reloadData()
        categoryCarousel.reloadData()
        itemsCarousel.reloadData()
    }
}

extension THLTVTopShelfViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    public func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        if collectionView === controlPanel.styleCarousel.collectionView {
            return styles.count
        }
        if collectionView === controlPanel.shapeCarousel.collectionView {
            return shapes.count
        }
        if collectionView === presetsCarousel.collectionView {
            return viewModel.presets.count
        }
        if collectionView === categoryCarousel.collectionView {
            return viewModel.categories.count
        }
        if collectionView === itemsCarousel.collectionView {
            return viewModel.filteredItems.count
        }
        return 0
    }

    public func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        if collectionView === controlPanel.styleCarousel.collectionView ||
            collectionView === controlPanel.shapeCarousel.collectionView ||
            collectionView === categoryCarousel.collectionView {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: THLTVTopShelfPillChipCell.reuseIdentifier,
                for: indexPath
            ) as? THLTVTopShelfPillChipCell else {
                return UICollectionViewCell()
            }

            if collectionView === controlPanel.styleCarousel.collectionView {
                let style = styles[indexPath.item]
                cell.configure(
                    title: style.displayName,
                    symbolName: style.symbolName,
                    isSelected: viewModel.selectedStyle == style,
                    theme: theme
                )
            } else if collectionView === controlPanel.shapeCarousel.collectionView {
                let shape = shapes[indexPath.item]
                cell.configure(
                    title: shape.displayName,
                    symbolName: shape.symbolName,
                    isSelected: viewModel.selectedImageShape == shape,
                    isEnabled: viewModel.selectedStyle.supportsCustomImageShape,
                    theme: theme
                )
            } else {
                let category = viewModel.categories[indexPath.item]
                cell.configure(
                    title: category,
                    symbolName: nil,
                    isSelected: viewModel.selectedCategory == category,
                    theme: theme
                )
            }
            return cell
        }

        if collectionView === presetsCarousel.collectionView {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: THLTVTopShelfOptionCardCell.reuseIdentifier,
                for: indexPath
            ) as? THLTVTopShelfOptionCardCell else {
                return UICollectionViewCell()
            }
            let preset = viewModel.presets[indexPath.item]
            cell.configure(
                title: preset.name,
                subtitle: preset.subtitle,
                symbolName: preset.symbolName,
                badge: preset.badge,
                isSelected: viewModel.selectedPresetID == preset.id,
                theme: theme
            )
            return cell
        }

        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: THLTVTopShelfItemCardCell.reuseIdentifier,
            for: indexPath
        ) as? THLTVTopShelfItemCardCell else {
            return UICollectionViewCell()
        }
        let item = viewModel.filteredItems[indexPath.item]
        let activeShape: THLTVTopShelfImageShape = viewModel.selectedStyle.supportsCustomImageShape
            ? viewModel.selectedImageShape
            : .hdtv
        cell.configure(
            item: item,
            selectionOrder: viewModel.selectedStyle.usesSelectedItems
                ? viewModel.selectionOrder(for: item.id)
                : nil,
            imageShape: activeShape,
            theme: theme
        )
        return cell
    }

    public func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        if collectionView === controlPanel.styleCarousel.collectionView {
            viewModel.selectStyle(styles[indexPath.item])
        } else if collectionView === controlPanel.shapeCarousel.collectionView {
            if !viewModel.selectedStyle.supportsCustomImageShape {
                headerBar.showStatusMessage("请先选择「卡片分组」模式以自定义卡片比例")
                return
            }
            viewModel.selectImageShape(shapes[indexPath.item])
        } else if collectionView === presetsCarousel.collectionView {
            viewModel.applyPreset(viewModel.presets[indexPath.item])
        } else if collectionView === categoryCarousel.collectionView {
            viewModel.selectCategory(viewModel.categories[indexPath.item])
        } else if collectionView === itemsCarousel.collectionView {
            viewModel.toggleItemSelection(viewModel.filteredItems[indexPath.item])
        }
    }
}
