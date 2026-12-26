import UIKit

/// Dedicated tvOS grid picker for choosing the host app's desktop App Icon.
/// Selecting any card immediately applies the alternate icon and saves automatically.
public final class THLTVAppIconPickerViewController: UIViewController {
    private let viewModel: THLTVAppIconPickerViewModel
    private let theme: THLTVTopShelfTheme
    private let headerBar: THLTVTopShelfHeaderBarView
    private let collectionView: UICollectionView
    private let flowLayout = UICollectionViewFlowLayout()

    public init(configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()) {
        self.viewModel = THLTVAppIconPickerViewModel(configuration: configuration)
        self.theme = configuration.theme
        self.headerBar = THLTVTopShelfHeaderBarView(
            title: configuration.appIconPageTitle,
            subtitle: configuration.appIconPageSubtitle,
            theme: configuration.theme
        )

        self.flowLayout.scrollDirection = .vertical
        self.flowLayout.itemSize = THLTVTopShelfLayoutMetrics.appIconGridCardSize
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
        let backdropView = THLTVMechaBackdropView(theme: theme)

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = theme.transparentColor
        collectionView.clipsToBounds = true
        collectionView.remembersLastFocusedIndexPath = true
        collectionView.register(
            THLTVAppIconCardCell.self,
            forCellWithReuseIdentifier: THLTVAppIconCardCell.reuseIdentifier
        )
        collectionView.dataSource = self
        collectionView.delegate = self

        view.addSubview(backdropView)
        view.addSubview(headerBar)
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            backdropView.topAnchor.constraint(equalTo: view.topAnchor),
            backdropView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backdropView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backdropView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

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
        if let idx = viewModel.iconOptions.firstIndex(where: { $0.id == viewModel.selectedIconID }) {
            headerBar.updateActiveStatusText(String(format: "图标 #%02d", idx + 1))
        } else {
            headerBar.updateActiveStatusText("默认图标")
        }
        collectionView.reloadData()
    }
}

extension THLTVAppIconPickerViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    public func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        viewModel.iconOptions.count
    }

    public func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: THLTVAppIconCardCell.reuseIdentifier,
            for: indexPath
        ) as? THLTVAppIconCardCell else {
            return UICollectionViewCell()
        }
        let option = viewModel.iconOptions[indexPath.item]
        cell.configure(
            option: option,
            indexNumber: indexPath.item + 1,
            isSelected: viewModel.selectedIconID == option.id,
            theme: theme
        )
        return cell
    }

    public func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        let option = viewModel.iconOptions[indexPath.item]
        viewModel.selectIconAndSave(option)
    }
}
