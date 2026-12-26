import UIKit

/// Clean auto-save header bar displaying page title, subtitle, active status pill, and floating toast feedback.
public final class THLTVTopShelfHeaderBarView: UIView {
    private let titleAccentBar = UIView()
    private let titleStack = UIStackView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let statusPillView = UIView()
    private let statusIndicatorDot = UIView()
    private let statusPillLabel = UILabel()
    private let bottomHairline = UIView()
    private let toastBannerView = UIView()
    private let toastLabel = UILabel()

    private let theme: THLTVTopShelfTheme
    private var toastDismissWorkItem: DispatchWorkItem?

    public init(
        title: String,
        subtitle: String,
        theme: THLTVTopShelfTheme
    ) {
        self.theme = theme
        super.init(frame: .zero)
        setupViews(title: title, subtitle: subtitle)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateActiveStatusText(_ text: String) {
        statusPillLabel.text = "当前生效：\(text)"
    }

    public func showStatusMessage(_ message: String) {
        toastDismissWorkItem?.cancel()
        toastLabel.text = message
        toastBannerView.isHidden = false
        toastBannerView.alpha = 0.0

        UIView.animate(withDuration: 0.22) {
            self.toastBannerView.alpha = 1.0
        }

        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            UIView.animate(withDuration: 0.28, animations: {
                self.toastBannerView.alpha = 0.0
            }, completion: { _ in
                self.toastBannerView.isHidden = true
            })
        }
        toastDismissWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8, execute: workItem)
    }

    private func setupViews(title: String, subtitle: String) {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        backgroundColor = theme.transparentColor

        titleAccentBar.translatesAutoresizingMaskIntoConstraints = false
        titleAccentBar.backgroundColor = theme.accentColor
        titleAccentBar.layer.cornerRadius = 2
        titleAccentBar.layer.shadowColor = theme.accentColor.cgColor
        titleAccentBar.layer.shadowRadius = 10
        titleAccentBar.layer.shadowOffset = .zero
        titleAccentBar.layer.shadowOpacity = 0.75

        titleStack.translatesAutoresizingMaskIntoConstraints = false
        titleStack.axis = .vertical
        titleStack.spacing = 4

        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 36, weight: .heavy)
        titleLabel.textColor = theme.primaryTextColor

        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 19, weight: .regular)
        subtitleLabel.textColor = theme.secondaryTextColor

        titleStack.addArrangedSubview(titleLabel)
        titleStack.addArrangedSubview(subtitleLabel)

        statusPillView.translatesAutoresizingMaskIntoConstraints = false
        statusPillView.backgroundColor = theme.secondaryBackgroundColor
        statusPillView.layer.cornerRadius = 8
        statusPillView.layer.cornerCurve = .continuous
        statusPillView.layer.borderWidth = 1.5
        statusPillView.layer.borderColor = theme.accentColor.cgColor

        statusIndicatorDot.translatesAutoresizingMaskIntoConstraints = false
        statusIndicatorDot.backgroundColor = theme.accentColor
        statusIndicatorDot.layer.cornerRadius = 2

        statusPillLabel.translatesAutoresizingMaskIntoConstraints = false
        statusPillLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 18, weight: .bold)
        statusPillLabel.textColor = theme.primaryTextColor

        bottomHairline.translatesAutoresizingMaskIntoConstraints = false
        bottomHairline.backgroundColor = theme.accentColor.withAlphaComponent(0.45)

        toastBannerView.translatesAutoresizingMaskIntoConstraints = false
        toastBannerView.backgroundColor = theme.toastBackgroundColor
        toastBannerView.layer.cornerRadius = 8
        toastBannerView.layer.cornerCurve = .continuous
        toastBannerView.layer.borderWidth = 1.5
        toastBannerView.layer.borderColor = theme.accentColor.cgColor
        toastBannerView.isHidden = true

        toastLabel.translatesAutoresizingMaskIntoConstraints = false
        toastLabel.font = UIFont.systemFont(ofSize: 21, weight: .semibold)
        toastLabel.textColor = theme.primaryTextColor

        addSubview(titleAccentBar)
        addSubview(titleStack)
        addSubview(statusPillView)
        statusPillView.addSubview(statusIndicatorDot)
        statusPillView.addSubview(statusPillLabel)
        addSubview(bottomHairline)
        addSubview(toastBannerView)
        toastBannerView.addSubview(toastLabel)

        NSLayoutConstraint.activate([
            titleAccentBar.topAnchor.constraint(equalTo: titleStack.topAnchor, constant: 4),
            titleAccentBar.bottomAnchor.constraint(equalTo: titleStack.bottomAnchor, constant: -4),
            titleAccentBar.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            titleAccentBar.widthAnchor.constraint(equalToConstant: 5),

            titleStack.topAnchor.constraint(
                equalTo: topAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageTopInset
            ),
            titleStack.leadingAnchor.constraint(equalTo: titleAccentBar.trailingAnchor, constant: 16),
            titleStack.trailingAnchor.constraint(lessThanOrEqualTo: statusPillView.leadingAnchor, constant: -24),
            titleStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),

            bottomHairline.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            bottomHairline.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            bottomHairline.bottomAnchor.constraint(equalTo: bottomAnchor),
            bottomHairline.heightAnchor.constraint(equalToConstant: 1.5),

            statusPillView.centerYAnchor.constraint(equalTo: titleStack.centerYAnchor),
            statusPillView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),

            statusIndicatorDot.centerYAnchor.constraint(equalTo: statusPillView.centerYAnchor),
            statusIndicatorDot.leadingAnchor.constraint(equalTo: statusPillView.leadingAnchor, constant: 14),
            statusIndicatorDot.widthAnchor.constraint(equalToConstant: 8),
            statusIndicatorDot.heightAnchor.constraint(equalToConstant: 8),

            statusPillLabel.topAnchor.constraint(equalTo: statusPillView.topAnchor, constant: 8),
            statusPillLabel.bottomAnchor.constraint(equalTo: statusPillView.bottomAnchor, constant: -8),
            statusPillLabel.leadingAnchor.constraint(equalTo: statusIndicatorDot.trailingAnchor, constant: 10),
            statusPillLabel.trailingAnchor.constraint(equalTo: statusPillView.trailingAnchor, constant: -16),

            toastBannerView.topAnchor.constraint(equalTo: statusPillView.bottomAnchor, constant: 10),
            toastBannerView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            toastBannerView.leadingAnchor.constraint(
                greaterThanOrEqualTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),

            toastLabel.topAnchor.constraint(equalTo: toastBannerView.topAnchor, constant: 8),
            toastLabel.bottomAnchor.constraint(equalTo: toastBannerView.bottomAnchor, constant: -8),
            toastLabel.leadingAnchor.constraint(equalTo: toastBannerView.leadingAnchor, constant: 18),
            toastLabel.trailingAnchor.constraint(equalTo: toastBannerView.trailingAnchor, constant: -18)
        ])
    }
}
