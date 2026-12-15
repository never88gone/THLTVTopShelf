import UIKit

/// Top navigation bar for the Top Shelf picker with title, subtitle, action buttons, and status banner.
public final class THLTVTopShelfHeaderBarView: UIView {
    private let titleStack = UIStackView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let buttonContainer = UIView()
    private let buttonStack = UIStackView()
    private let resetButton: THLTVTopShelfActionButton
    private let saveButton: THLTVTopShelfActionButton
    private let statusBannerView = UIView()
    private let statusLabel = UILabel()

    private let theme: THLTVTopShelfTheme
    private var statusDismissWorkItem: DispatchWorkItem?

    public init(
        title: String,
        subtitle: String,
        theme: THLTVTopShelfTheme,
        onReset: @escaping () -> Void,
        onSave: @escaping () -> Void
    ) {
        self.theme = theme
        self.resetButton = THLTVTopShelfActionButton(
            title: "恢复默认",
            symbolName: "arrow.counterclockwise",
            isPrimary: false,
            theme: theme,
            onTap: onReset
        )
        self.saveButton = THLTVTopShelfActionButton(
            title: "保存并应用",
            symbolName: "checkmark.circle.fill",
            isPrimary: true,
            theme: theme,
            onTap: onSave
        )
        super.init(frame: .zero)
        setupViews(title: title, subtitle: subtitle)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateSaveState(hasUnsavedChanges: Bool) {
        saveButton.updateTitle(hasUnsavedChanges ? "保存并应用 *" : "保存并应用")
    }

    public func showStatusMessage(_ message: String) {
        statusDismissWorkItem?.cancel()
        statusLabel.text = message
        statusBannerView.isHidden = false
        statusBannerView.alpha = 0.0

        UIView.animate(withDuration: 0.25) {
            self.statusBannerView.alpha = 1.0
        }

        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            UIView.animate(withDuration: 0.30, animations: {
                self.statusBannerView.alpha = 0.0
            }, completion: { _ in
                self.statusBannerView.isHidden = true
            })
        }
        statusDismissWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5, execute: workItem)
    }

    private func setupViews(title: String, subtitle: String) {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        backgroundColor = theme.transparentColor

        titleStack.translatesAutoresizingMaskIntoConstraints = false
        titleStack.axis = .vertical
        titleStack.spacing = 6

        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 42, weight: .heavy)
        titleLabel.textColor = theme.primaryTextColor

        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 21, weight: .regular)
        subtitleLabel.textColor = theme.secondaryTextColor

        titleStack.addArrangedSubview(titleLabel)
        titleStack.addArrangedSubview(subtitleLabel)

        buttonContainer.translatesAutoresizingMaskIntoConstraints = false
        buttonContainer.clipsToBounds = false
        buttonContainer.backgroundColor = theme.transparentColor

        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        buttonStack.axis = .horizontal
        buttonStack.alignment = .center
        buttonStack.spacing = 28
        buttonStack.clipsToBounds = false
        buttonStack.addArrangedSubview(resetButton)
        buttonStack.addArrangedSubview(saveButton)

        statusBannerView.translatesAutoresizingMaskIntoConstraints = false
        statusBannerView.backgroundColor = theme.toastBackgroundColor
        statusBannerView.layer.cornerRadius = 14
        statusBannerView.layer.cornerCurve = .continuous
        statusBannerView.layer.borderWidth = 1.5
        statusBannerView.layer.borderColor = theme.successColor.cgColor
        statusBannerView.isHidden = true

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        statusLabel.textColor = theme.primaryTextColor

        addSubview(titleStack)
        addSubview(buttonContainer)
        buttonContainer.addSubview(buttonStack)
        addSubview(statusBannerView)
        statusBannerView.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            titleStack.topAnchor.constraint(
                equalTo: topAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageTopInset
            ),
            titleStack.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            titleStack.trailingAnchor.constraint(lessThanOrEqualTo: buttonContainer.leadingAnchor, constant: -32),

            buttonContainer.centerYAnchor.constraint(equalTo: titleStack.centerYAnchor),
            buttonContainer.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),

            buttonStack.topAnchor.constraint(equalTo: buttonContainer.topAnchor, constant: 18),
            buttonStack.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor, constant: -18),
            buttonStack.leadingAnchor.constraint(equalTo: buttonContainer.leadingAnchor, constant: 18),
            buttonStack.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor, constant: -18),

            statusBannerView.topAnchor.constraint(equalTo: titleStack.bottomAnchor, constant: 18),
            statusBannerView.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            statusBannerView.trailingAnchor.constraint(
                lessThanOrEqualTo: trailingAnchor,
                constant: -THLTVTopShelfLayoutMetrics.pageHorizontalInset
            ),
            statusBannerView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),

            statusLabel.topAnchor.constraint(equalTo: statusBannerView.topAnchor, constant: 10),
            statusLabel.bottomAnchor.constraint(equalTo: statusBannerView.bottomAnchor, constant: -10),
            statusLabel.leadingAnchor.constraint(equalTo: statusBannerView.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: statusBannerView.trailingAnchor, constant: -20)
        ])
    }
}
