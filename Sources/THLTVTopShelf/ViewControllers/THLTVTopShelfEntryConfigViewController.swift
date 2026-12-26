import UIKit

/// Modal editor view controller allowing users to customize Top Shelf card entry metadata,
/// deep-link routing paths, section title, and carousel presentation mode.
public final class THLTVTopShelfEntryConfigViewController: UIViewController {
    public var onSave: ((_ entryConfig: THLTVTopShelfEntryConfig, _ sectionTitle: String, _ carouselMode: THLTVTopShelfCarouselMode) -> Void)?

    private let theme: THLTVTopShelfTheme
    private var entryConfig: THLTVTopShelfEntryConfig
    private var sectionTitle: String
    private var carouselMode: THLTVTopShelfCarouselMode

    private let panelView = UIView()
    private let headerLabel = UILabel()
    private let helperLabel = UILabel()
    private let toggleEntryButton: THLTVTopShelfOptionChipButton
    private var modeButtons: [THLTVTopShelfCarouselMode: THLTVTopShelfOptionChipButton] = [:]

    private let sectionField = UITextField()
    private let titleField = UITextField()
    private let subtitleField = UITextField()
    private let badgeField = UITextField()
    private let deepLinkField = UITextField()
    private let playPathField = UITextField()

    private let saveButton: THLTVTopShelfOptionChipButton
    private let cancelButton: THLTVTopShelfOptionChipButton

    public init(
        entryConfig: THLTVTopShelfEntryConfig,
        sectionTitle: String,
        carouselMode: THLTVTopShelfCarouselMode,
        theme: THLTVTopShelfTheme
    ) {
        self.entryConfig = entryConfig
        self.sectionTitle = sectionTitle
        self.carouselMode = carouselMode
        self.theme = theme
        self.toggleEntryButton = THLTVTopShelfOptionChipButton(
            title: entryConfig.enabled ? "显示文字与按钮：开启" : "显示文字与按钮：关闭",
            symbolName: entryConfig.enabled ? "checkmark.circle.fill" : "circle",
            theme: theme
        )
        self.saveButton = THLTVTopShelfOptionChipButton(
            title: "保存并应用到桌面",
            symbolName: "checkmark.seal.fill",
            theme: theme,
            isProminent: true
        )
        self.cancelButton = THLTVTopShelfOptionChipButton(
            title: "取消",
            symbolName: "xmark",
            theme: theme
        )
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        syncChips()
    }

    private func setupUI() {
        view.backgroundColor = theme.previewOverlayColor

        panelView.translatesAutoresizingMaskIntoConstraints = false
        panelView.backgroundColor = theme.secondaryBackgroundColor
        panelView.layer.cornerRadius = 12
        panelView.layer.cornerCurve = .continuous
        panelView.layer.borderWidth = 2
        panelView.layer.borderColor = theme.accentColor.withAlphaComponent(0.65).cgColor
        panelView.clipsToBounds = false

        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = "设置桌面显示的文字与点击跳转"
        headerLabel.font = UIFont.systemFont(ofSize: 34, weight: .heavy)
        headerLabel.textColor = theme.primaryTextColor

        helperLabel.translatesAutoresizingMaskIntoConstraints = false
        helperLabel.text = "仅在「带操作按钮」「带简介详情」或「分栏切换」时会在桌面显示；若只想看纯净大图/视频，请选「无按钮纯图」。"
        helperLabel.font = UIFont.systemFont(ofSize: 20, weight: .regular)
        helperLabel.textColor = theme.secondaryTextColor
        helperLabel.numberOfLines = 2

        toggleEntryButton.onSelect = { [weak self] in
            guard let self else { return }
            self.entryConfig.enabled.toggle()
            if self.entryConfig.enabled && self.carouselMode == .pure {
                self.carouselMode = .actions
            } else if !self.entryConfig.enabled && self.carouselMode != .pure {
                self.carouselMode = .pure
            }
            self.syncChips()
        }

        let modeRow = UIStackView()
        modeRow.translatesAutoresizingMaskIntoConstraints = false
        modeRow.axis = .horizontal
        modeRow.spacing = 16
        modeRow.clipsToBounds = false
        for mode in THLTVTopShelfCarouselMode.allCases {
            let title: String
            switch mode {
            case .pure: title = "无按钮纯图"
            case .actions: title = "带操作按钮"
            case .details: title = "带简介详情"
            }
            let btn = THLTVTopShelfOptionChipButton(title: title, theme: theme)
            btn.onSelect = { [weak self] in
                self?.carouselMode = mode
                self?.entryConfig.enabled = (mode != .pure)
                self?.syncChips()
            }
            modeButtons[mode] = btn
            modeRow.addArrangedSubview(btn)
        }

        let formStack = UIStackView()
        formStack.translatesAutoresizingMaskIntoConstraints = false
        formStack.axis = .vertical
        formStack.spacing = 16

        configureField(sectionField, text: sectionTitle, placeholder: "仅「分栏切换」顶部显示的栏目名，如：今晚看点啥")
        configureField(titleField, text: entryConfig.customTitle, placeholder: "左下角大字标题（留空则显示卡片默认标题）")
        configureField(subtitleField, text: entryConfig.customSubtitle, placeholder: "标题下方简介（仅「带简介详情」显示）")
        configureField(badgeField, text: entryConfig.customBadge, placeholder: "标题上方小标签（如：4K / 热播 / 独家）")
        configureField(deepLinkField, text: entryConfig.deepLinkPath, placeholder: "点卡片或“更多信息”打开的路径，如：detail/featured")
        configureField(playPathField, text: entryConfig.playActionPath, placeholder: "点“播放”按钮打开的路径，如：play/featured")

        formStack.addArrangedSubview(makeLabeledRow("栏目名称", field: sectionField))
        formStack.addArrangedSubview(makeLabeledRow("显示标题", field: titleField))
        formStack.addArrangedSubview(makeLabeledRow("简介描述", field: subtitleField))
        formStack.addArrangedSubview(makeLabeledRow("小角标", field: badgeField))
        formStack.addArrangedSubview(makeLabeledRow("点卡跳转", field: deepLinkField))
        formStack.addArrangedSubview(makeLabeledRow("播放跳转", field: playPathField))

        saveButton.onSelect = { [weak self] in
            self?.handleSave()
        }
        cancelButton.onSelect = { [weak self] in
            self?.dismiss(animated: true)
        }

        let actionRow = UIStackView(arrangedSubviews: [saveButton, cancelButton])
        actionRow.translatesAutoresizingMaskIntoConstraints = false
        actionRow.axis = .horizontal
        actionRow.spacing = 24
        actionRow.clipsToBounds = false

        view.addSubview(panelView)
        panelView.addSubview(headerLabel)
        panelView.addSubview(helperLabel)
        panelView.addSubview(toggleEntryButton)
        panelView.addSubview(modeRow)
        panelView.addSubview(formStack)
        panelView.addSubview(actionRow)

        NSLayoutConstraint.activate([
            panelView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panelView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            panelView.widthAnchor.constraint(equalToConstant: 1220),

            headerLabel.topAnchor.constraint(equalTo: panelView.topAnchor, constant: 32),
            headerLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 44),
            headerLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -44),

            helperLabel.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 10),
            helperLabel.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor),
            helperLabel.trailingAnchor.constraint(equalTo: headerLabel.trailingAnchor),

            toggleEntryButton.topAnchor.constraint(equalTo: helperLabel.bottomAnchor, constant: 18),
            toggleEntryButton.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor),

            modeRow.centerYAnchor.constraint(equalTo: toggleEntryButton.centerYAnchor),
            modeRow.leadingAnchor.constraint(equalTo: toggleEntryButton.trailingAnchor, constant: 28),

            formStack.topAnchor.constraint(equalTo: toggleEntryButton.bottomAnchor, constant: 24),
            formStack.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor),
            formStack.trailingAnchor.constraint(equalTo: headerLabel.trailingAnchor),

            actionRow.topAnchor.constraint(equalTo: formStack.bottomAnchor, constant: 30),
            actionRow.trailingAnchor.constraint(equalTo: headerLabel.trailingAnchor),
            actionRow.bottomAnchor.constraint(equalTo: panelView.bottomAnchor, constant: -36)
        ])
    }

    private func configureField(_ field: UITextField, text: String, placeholder: String) {
        field.translatesAutoresizingMaskIntoConstraints = false
        field.text = text
        field.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: theme.secondaryTextColor]
        )
        field.textColor = theme.primaryTextColor
        field.backgroundColor = theme.inputFieldBackgroundColor
        field.font = UIFont.systemFont(ofSize: 22, weight: .medium)
        field.layer.cornerRadius = 12
        field.layer.borderWidth = 1.5
        field.layer.borderColor = theme.borderColor.cgColor
        field.heightAnchor.constraint(equalToConstant: 56).isActive = true
    }

    private func makeLabeledRow(_ labelText: String, field: UITextField) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 20

        let label = UILabel()
        label.text = labelText
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        label.textColor = theme.secondaryTextColor
        label.widthAnchor.constraint(equalToConstant: 140).isActive = true

        row.addArrangedSubview(label)
        row.addArrangedSubview(field)
        return row
    }

    private func syncChips() {
        toggleEntryButton.updateTitle(
            entryConfig.enabled ? "显示文字与按钮：开启" : "显示文字与按钮：关闭",
            symbolName: entryConfig.enabled ? "checkmark.circle.fill" : "circle"
        )
        toggleEntryButton.setChipSelected(entryConfig.enabled)
        for (mode, button) in modeButtons {
            button.setChipSelected(mode == carouselMode)
        }
    }

    private func handleSave() {
        entryConfig.customTitle = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        entryConfig.customSubtitle = subtitleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        entryConfig.customBadge = badgeField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let deep = deepLinkField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let play = playPathField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !deep.isEmpty { entryConfig.deepLinkPath = deep }
        if !play.isEmpty { entryConfig.playActionPath = play }

        let trimmedSection = sectionField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let finalSection = trimmedSection.isEmpty ? sectionTitle : trimmedSection
        onSave?(entryConfig, finalSection, carouselMode)
        dismiss(animated: true)
    }
}
