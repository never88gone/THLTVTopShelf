import UIKit

/// Horizontal card list container with enforced four-sided tvOS focus safe insets
/// so scaled cards and shadows are never clipped by parent bounds.
public final class THLTVTopShelfHorizontalCarouselView: UIView {
    public let collectionView: UICollectionView
    private let flowLayout: UICollectionViewFlowLayout
    private let edgeInsets: UIEdgeInsets
    private var heightConstraint: NSLayoutConstraint?

    public init(
        itemSize: CGSize,
        edgeInsets: UIEdgeInsets = THLTVTopShelfLayoutMetrics.cardListEdgeInsets,
        interItemSpacing: CGFloat = THLTVTopShelfLayoutMetrics.cardInterItemSpacing,
        theme: THLTVTopShelfTheme
    ) {
        self.edgeInsets = edgeInsets
        self.flowLayout = UICollectionViewFlowLayout()
        self.flowLayout.scrollDirection = .horizontal
        self.flowLayout.itemSize = itemSize
        self.flowLayout.sectionInset = edgeInsets
        self.flowLayout.minimumLineSpacing = interItemSpacing
        self.flowLayout.minimumInteritemSpacing = interItemSpacing

        self.collectionView = UICollectionView(frame: .zero, collectionViewLayout: flowLayout)
        super.init(frame: .zero)

        setupViews(itemSize: itemSize, theme: theme)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Updates card dimensions and automatically recomputes container height while keeping safe insets.
    public func updateItemSize(_ newSize: CGSize) {
        guard flowLayout.itemSize != newSize else { return }
        flowLayout.itemSize = newSize
        heightConstraint?.constant = totalHeight(for: newSize)
        flowLayout.invalidateLayout()
    }

    public func reloadData() {
        collectionView.reloadData()
    }

    private func totalHeight(for itemSize: CGSize) -> CGFloat {
        itemSize.height + edgeInsets.top + edgeInsets.bottom
    }

    private func setupViews(itemSize: CGSize, theme: THLTVTopShelfTheme) {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        backgroundColor = theme.transparentColor

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.clipsToBounds = false
        collectionView.backgroundColor = theme.transparentColor
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.remembersLastFocusedIndexPath = true

        addSubview(collectionView)

        let computedHeight = totalHeight(for: itemSize)
        let height = heightAnchor.constraint(equalToConstant: computedHeight)
        heightConstraint = height

        NSLayoutConstraint.activate([
            height,
            collectionView.topAnchor.constraint(equalTo: topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
