import UIKit

/// Section title and auxiliary hint header displayed above each focusable card carousel.
public final class THLTVTopShelfSectionHeaderView: UIView {
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()

    public init(title: String, detail: String? = nil, theme: THLTVTopShelfTheme) {
        super.init(frame: .zero)
        setupViews()
        configure(title: title, detail: detail, theme: theme)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func configure(title: String, detail: String?, theme: THLTVTopShelfTheme) {
        backgroundColor = theme.transparentColor
        titleLabel.text = title
        titleLabel.textColor = theme.primaryTextColor
        detailLabel.text = detail
        detailLabel.textColor = theme.secondaryTextColor
        detailLabel.isHidden = (detail == nil || detail?.isEmpty == true)
    }

    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        titleLabel.setContentHuggingPriority(.required, for: .horizontal)

        detailLabel.translatesAutoresizingMaskIntoConstraints = false
        detailLabel.font = UIFont.systemFont(ofSize: 24, weight: .medium)
        detailLabel.textAlignment = .right

        addSubview(titleLabel)
        addSubview(detailLabel)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),

            detailLabel.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 24),
            detailLabel.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            detailLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor)
        ])
    }
}
