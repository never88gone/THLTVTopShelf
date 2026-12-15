import UIKit

/// Dual-column compact control bar placing Display Style pills and Aspect Ratio pills side-by-side
/// to keep the Apple TV first screen clean and uncluttered.
public final class THLTVTopShelfControlPanelView: UIView {
    public let styleCarousel: THLTVTopShelfHorizontalCarouselView
    public let shapeCarousel: THLTVTopShelfHorizontalCarouselView

    private let styleTitleLabel = UILabel()
    private let shapeTitleLabel = UILabel()
    private let shapeHintLabel = UILabel()
    private let dividerView = UIView()
    private let theme: THLTVTopShelfTheme

    public init(theme: THLTVTopShelfTheme) {
        self.theme = theme
        self.styleCarousel = THLTVTopShelfHorizontalCarouselView(
            itemSize: THLTVTopShelfLayoutMetrics.stylePillSize,
            edgeInsets: THLTVTopShelfLayoutMetrics.dualColumnPillInsets,
            interItemSpacing: 16.0,
            theme: theme
        )
        self.shapeCarousel = THLTVTopShelfHorizontalCarouselView(
            itemSize: THLTVTopShelfLayoutMetrics.shapePillSize,
            edgeInsets: THLTVTopShelfLayoutMetrics.dualColumnPillInsets,
            interItemSpacing: 16.0,
            theme: theme
        )
        super.init(frame: .zero)
        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateShapeHint(_ text: String) {
        shapeHintLabel.text = text
    }

    public func reloadData() {
        styleCarousel.reloadData()
        shapeCarousel.reloadData()
    }

    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        backgroundColor = theme.transparentColor

        styleTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        styleTitleLabel.text = "展示风格"
        styleTitleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        styleTitleLabel.textColor = theme.primaryTextColor

        shapeTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        shapeTitleLabel.text = "卡片比例"
        shapeTitleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        shapeTitleLabel.textColor = theme.primaryTextColor

        shapeHintLabel.translatesAutoresizingMaskIntoConstraints = false
        shapeHintLabel.font = UIFont.systemFont(ofSize: 19, weight: .medium)
        shapeHintLabel.textColor = theme.secondaryTextColor

        dividerView.translatesAutoresizingMaskIntoConstraints = false
        dividerView.backgroundColor = theme.dividerColor

        addSubview(styleTitleLabel)
        addSubview(styleCarousel)
        addSubview(dividerView)
        addSubview(shapeTitleLabel)
        addSubview(shapeHintLabel)
        addSubview(shapeCarousel)

        let styleColumnWidth: CGFloat = 4 * THLTVTopShelfLayoutMetrics.stylePillSize.width + 3 * 16.0 + 40.0

        NSLayoutConstraint.activate([
            styleTitleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            styleTitleLabel.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),

            styleCarousel.topAnchor.constraint(equalTo: styleTitleLabel.bottomAnchor, constant: 2),
            styleCarousel.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset - 20.0
            ),
            styleCarousel.widthAnchor.constraint(equalToConstant: styleColumnWidth),
            styleCarousel.bottomAnchor.constraint(equalTo: bottomAnchor),

            dividerView.leadingAnchor.constraint(equalTo: styleCarousel.trailingAnchor, constant: 18),
            dividerView.topAnchor.constraint(equalTo: styleTitleLabel.topAnchor, constant: 6),
            dividerView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
            dividerView.widthAnchor.constraint(equalToConstant: 1.5),

            shapeTitleLabel.centerYAnchor.constraint(equalTo: styleTitleLabel.centerYAnchor),
            shapeTitleLabel.leadingAnchor.constraint(equalTo: dividerView.trailingAnchor, constant: 34),

            shapeHintLabel.centerYAnchor.constraint(equalTo: shapeTitleLabel.centerYAnchor),
            shapeHintLabel.leadingAnchor.constraint(equalTo: shapeTitleLabel.trailingAnchor, constant: 16),
            shapeHintLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),

            shapeCarousel.topAnchor.constraint(equalTo: shapeTitleLabel.bottomAnchor, constant: 2),
            shapeCarousel.leadingAnchor.constraint(equalTo: dividerView.trailingAnchor, constant: 14),
            shapeCarousel.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -(THLTVTopShelfLayoutMetrics.pageHorizontalInset - 20.0)
            ),
            shapeCarousel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
