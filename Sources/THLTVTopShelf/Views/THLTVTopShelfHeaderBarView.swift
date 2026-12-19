import UIKit

/// Clean auto-save header bar displaying page title, subtitle, active status pill, and floating toast feedback.
public final class THLTVTopShelfHeaderBarView: UIView {
    private let titleStack = UIStackView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let statusPillView = UIView()
    private let statusPillLabel = UILabel()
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

        titleStack.translatesAutoresizingMaskIntoConstraints = false
        titleStack.axis = .vertical
        titleStack.spacing = 6

        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 44, weight: .heavy)
        titleLabel.textColor = theme.primaryTextColor

        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 22, weight: .regular)
        subtitleLabel.textColor = theme.secondaryTextColor

        titleStack.addArrangedSubview(titleLabel)
        titleStack.addArrangedSubview(subtitleLabel)

        statusPillView.translatesAutoresizingMaskIntoConstraints = false
        statusPillView.backgroundColor = theme.chipSelectedBackgroundColor
        statusPillView.layer.cornerRadius = 18
        statusPillView.layer.cornerCurve = .continuous
        statusPillView.layer.borderWidth = 1.5
        statusPillView.layer.borderColor = theme.accentColor.cgColor

        statusPillLabel.translatesAutoresizingMaskIntoConstraints = false
        statusPillLabel.font = UIFont.systemFont(ofSize: 21, weight: .bold)
        statusPillLabel.textColor = theme.primaryTextColor

        toastBannerView.translatesAutoresizingMaskIntoConstraints = false
        toastBannerView.backgroundColor = theme.toastBackgroundColor
        toastBannerView.layer.cornerRadius = 14
        toastBannerView.layer.cornerCurve = .continuous
        toastBannerView.layer.borderWidth = 1.5
        toastBannerView.layer.borderColor = theme.successColor.cgColor
        toastBannerView.isHidden = true

        toastLabel.translatesAutoresizingMaskIntoConstraints = false
        toastLabel.font = UIFont.systemFont(ofSize: 21, weight: .semibold)
        toastLabel.textColor = theme.primaryTextColor

        addSubview(titleStack)
        addSubview(statusPillView)
        statusPillView.addSubview(statusPillLabel)
        addSubview(toastBannerView)
        toastBannerView.addSubview(toastLabel)

        NSLayoutConstraint.activate([
            titleStack.topAnchor.constraint(
                equalTo: topAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageTopInset
            ),
            titleStack.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            titleStack.trailingAnchor.constraint(lessThanOrEqualTo: statusPillView.leadingAnchor, constant: -28),
            titleStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),

            statusPillView.centerYAnchor.constraint(equalTo: titleStack.centerYAnchor),
            statusPillView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),

            statusPillLabel.topAnchor.constraint(equalTo: statusPillView.topAnchor, constant: 12),
            statusPillLabel.bottomAnchor.constraint(equalTo: statusPillView.bottomAnchor, constant: -12),
            statusPillLabel.leadingAnchor.constraint(equalTo: statusPillView.leadingAnchor, constant: 22),
            statusPillLabel.trailingAnchor.constraint(equalTo: statusPillView.trailingAnchor, constant: -22),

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
