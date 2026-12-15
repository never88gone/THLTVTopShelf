import UIKit

/// Dedicated tvOS grid picker for choosing the Top Shelf artwork.
/// Selecting any card immediately saves and updates Apple TV Top Shelf automatically.
public final class THLTVTopShelfViewController: UIViewController {
    private let viewModel: THLTVTopShelfPickerViewModel
    private let theme: THLTVTopShelfTheme
    private let headerBar: THLTVTopShelfHeaderBarView
    private let collectionView: UICollectionView
    private let flowLayout = UICollectionViewFlowLayout()

    public init(configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()) {
        self.viewModel = THLTVTopShelfPickerViewModel(configuration: configuration)
        self.theme = configuration.theme
        self.headerBar = THLTVTopShelfHeaderBarView(
            title: configuration.pageTitle,
            subtitle: configuration.pageSubtitle,
            theme: configuration.theme
        )

        self.flowLayout.scrollDirection = .vertical
        self.flowLayout.itemSize = THLTVTopShelfLayoutMetrics.topShelfGridCardSize
        self.flowLayout.sectionInset = THLTVTopShelfLayoutMetrics.cardListEdgeInsets
        self.flowLayout.minimumInteritemSpacing = THLTVTopShelfLayoutMetrics.cardInterItemSpacing
        self.flowLayout.minimumLineSpacing = THLTVTopShelfLayoutMetrics.cardLineSpacing
        self.collectionView = UICollectionView(frame: .zero, collectionViewLayout: flowLayout)

        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        bindViewModel()
        refreshUI()
    }

    private func setupViews() {
        view.backgroundColor = theme.backgroundColor

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = theme.transparentColor
        collectionView.clipsToBounds = true
        collectionView.remembersLastFocusedIndexPath = true
        collectionView.register(
            THLTVTopShelfItemCardCell.self,
            forCellWithReuseIdentifier: THLTVTopShelfItemCardCell.reuseIdentifier
        )
        collectionView.dataSource = self
        collectionView.delegate = self

        view.addSubview(headerBar)
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            headerBar.topAnchor.constraint(equalTo: view.topAnchor),
            headerBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            collectionView.topAnchor.constraint(equalTo: headerBar.bottomAnchor, constant: 6),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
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
        if viewModel.isUsingAppOriginal {
            headerBar.updateActiveStatusText("App 原版 Top Shelf")
        } else if let selectedID = viewModel.selectedItemID,
                  let item = viewModel.availableItems.first(where: { $0.id == selectedID }) {
            headerBar.updateActiveStatusText(item.title)
        } else {
            headerBar.updateActiveStatusText("默认推荐")
        }
        collectionView.reloadData()
    }
}

extension THLTVTopShelfViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    public func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        // Index 0 is always "Use App Original Top Shelf", followed by all available artworks.
        1 + viewModel.availableItems.count
    }

    public func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: THLTVTopShelfItemCardCell.reuseIdentifier,
            for: indexPath
        ) as? THLTVTopShelfItemCardCell else {
            return UICollectionViewCell()
        }

        if indexPath.item == 0 {
            cell.configureAppOriginal(
                appDisplayName: viewModel.configuration.appDisplayName,
                previewImageName: viewModel.configuration.originalTopShelfPreviewImageName,
                isSelected: viewModel.isUsingAppOriginal,
                theme: theme
            )
            return cell
        }

        let item = viewModel.availableItems[indexPath.item - 1]
        cell.configure(
            item: item,
            isSelected: viewModel.isItemSelected(item.id),
            theme: theme
        )
        return cell
    }

    public func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        if indexPath.item == 0 {
            viewModel.selectAppOriginalAndSave()
        } else {
            let item = viewModel.availableItems[indexPath.item - 1]
            viewModel.selectItemAndSave(item)
        }
    }
}
