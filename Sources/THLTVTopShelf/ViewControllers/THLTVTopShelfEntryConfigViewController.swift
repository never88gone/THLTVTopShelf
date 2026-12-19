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
            title: entryConfig.enabled ? "自定义卡片入口：已开启" : "自定义卡片入口：已关闭",
            symbolName: entryConfig.enabled ? "checkmark.circle.fill" : "circle",
            theme: theme
        )
        self.saveButton = THLTVTopShelfOptionChipButton(
            title: "保存并应用到 Top Shelf",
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
        panelView.layer.cornerRadius = 28
        panelView.layer.cornerCurve = .continuous
        panelView.layer.borderWidth = 2
        panelView.layer.borderColor = theme.borderColor.cgColor
        panelView.clipsToBounds = false

        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = "配置 Top Shelf 卡片入口与展示样式"
        headerLabel.font = UIFont.systemFont(ofSize: 34, weight: .heavy)
        headerLabel.textColor = theme.primaryTextColor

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
            let btn = THLTVTopShelfOptionChipButton(title: mode.displayName, theme: theme)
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

        configureField(sectionField, text: sectionTitle, placeholder: "分组/栏目名称（如：精选推荐）")
        configureField(titleField, text: entryConfig.customTitle, placeholder: "卡片自定义标题（留空则使用每张条目原标题）")
        configureField(subtitleField, text: entryConfig.customSubtitle, placeholder: "卡片简介 / 副标题")
        configureField(badgeField, text: entryConfig.customBadge, placeholder: "卡片顶部角标（如：热播 / VIP）")
        configureField(deepLinkField, text: entryConfig.deepLinkPath, placeholder: "点击卡片跳转路径（如：detail/featured）")
        configureField(playPathField, text: entryConfig.playActionPath, placeholder: "播放按钮跳转路径（如：play/featured）")

        formStack.addArrangedSubview(makeLabeledRow("分组标题", field: sectionField))
        formStack.addArrangedSubview(makeLabeledRow("卡片标题", field: titleField))
        formStack.addArrangedSubview(makeLabeledRow("卡片简介", field: subtitleField))
        formStack.addArrangedSubview(makeLabeledRow("卡片角标", field: badgeField))
        formStack.addArrangedSubview(makeLabeledRow("跳转路径", field: deepLinkField))
        formStack.addArrangedSubview(makeLabeledRow("播放路径", field: playPathField))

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
        panelView.addSubview(toggleEntryButton)
        panelView.addSubview(modeRow)
        panelView.addSubview(formStack)
        panelView.addSubview(actionRow)

        NSLayoutConstraint.activate([
            panelView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panelView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            panelView.widthAnchor.constraint(equalToConstant: 1180),

            headerLabel.topAnchor.constraint(equalTo: panelView.topAnchor, constant: 36),
            headerLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 44),
            headerLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -44),

            toggleEntryButton.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 22),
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
            entryConfig.enabled ? "自定义卡片入口：已开启" : "自定义卡片入口：已关闭",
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
