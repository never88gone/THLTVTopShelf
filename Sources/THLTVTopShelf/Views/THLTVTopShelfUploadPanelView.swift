import UIKit

/// Dedicated panel for the "上传图片/视频" tab displaying LAN QR upload instructions
/// and the user's uploaded image/video gallery.
public final class THLTVTopShelfUploadPanelView: UIView, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    public var onItemActivated: ((THLTVTopShelfItem) -> Void)?
    public var onRestartServerTapped: (() -> Void)?

    private let leftPanel = UIView()
    private let qrCard = UIView()
    private let qrImageView = UIImageView()
    private let serverTitleLabel = UILabel()
    private let serverURLLabel = UILabel()
    private let guideLabel = UILabel()
    private let capabilityLabel = UILabel()
    private let refreshServerButton: THLTVTopShelfOptionChipButton

    private let rightHeaderLabel = UILabel()
    private let emptyHintLabel = UILabel()
    private let collectionView: UICollectionView

    private let theme: THLTVTopShelfTheme
    private var uploadedItems: [THLTVTopShelfItem] = []
    private var selectedOrderMap: [String: Int] = [:]
    private var resolveLocalURL: ((THLTVTopShelfItem) -> URL?)?

    public init(theme: THLTVTopShelfTheme) {
        self.theme = theme
        self.refreshServerButton = THLTVTopShelfOptionChipButton(
            title: "刷新局域网上传地址",
            symbolName: "arrow.clockwise",
            theme: theme
        )
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 22
        layout.minimumLineSpacing = 22
        layout.sectionInset = THLTVTopShelfLayoutMetrics.nestedGridEdgeInsets
        self.collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(frame: .zero)
        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateContent(
        serverURL: String?,
        hasAppGroupContainer: Bool,
        items: [THLTVTopShelfItem],
        selectedOrderMap: [String: Int],
        localImageResolver: @escaping (THLTVTopShelfItem) -> URL?
    ) {
        self.uploadedItems = items
        self.selectedOrderMap = selectedOrderMap
        self.resolveLocalURL = localImageResolver

        if let serverURL, !serverURL.isEmpty {
            serverURLLabel.text = serverURL
            qrImageView.image = THLTVTopShelfQRCodeGenerator.makeImage(
                for: serverURL,
                size: 260,
                theme: theme
            )
        } else {
            serverURLLabel.text = "暂未获取到局域网 IP（可使用上方添加链接按钮）"
            qrImageView.image = nil
        }

        if hasAppGroupContainer {
            capabilityLabel.text = "支持本地视频直播：上传的照片与 MP4 视频均可在电视桌面全屏播放。"
            capabilityLabel.textColor = theme.successColor
        } else {
            capabilityLabel.text = "照片上传后可直接在桌面轮播；本地视频仅显示封面，播视频请用「填视频链接」或「试用内置动态视频」。"
            capabilityLabel.textColor = theme.warningTextColor
        }

        emptyHintLabel.isHidden = !items.isEmpty
        collectionView.reloadData()
    }

    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        uploadedItems.count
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
        let item = uploadedItems[indexPath.item]
        let order = selectedOrderMap[item.id]
        let cardSize = THLTVTopShelfLayoutMetrics.uploadedGridCardSize
        cell.configure(
            item: item,
            indexNumber: indexPath.item + 1,
            isSelected: order != nil,
            selectionOrder: order,
            localImageURL: resolveLocalURL?(item),
            renderSize: CGSize(width: cardSize.width * 2, height: cardSize.height * 2),
            theme: theme
        )
        return cell
    }

    public func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        THLTVTopShelfLayoutMetrics.uploadedGridCardSize
    }

    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = uploadedItems[indexPath.item]
        onItemActivated?(item)
    }

    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        backgroundColor = theme.transparentColor

        leftPanel.translatesAutoresizingMaskIntoConstraints = false
        leftPanel.backgroundColor = theme.secondaryBackgroundColor
        leftPanel.layer.cornerRadius = 24
        leftPanel.layer.cornerCurve = .continuous
        leftPanel.layer.borderWidth = 1.5
        leftPanel.layer.borderColor = theme.borderColor.cgColor
        leftPanel.clipsToBounds = false

        qrCard.translatesAutoresizingMaskIntoConstraints = false
        qrCard.backgroundColor = theme.qrBackgroundColor
        qrCard.layer.cornerRadius = 20
        qrCard.layer.cornerCurve = .continuous

        qrImageView.translatesAutoresizingMaskIntoConstraints = false
        qrImageView.contentMode = .scaleAspectFit

        serverTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        serverTitleLabel.text = "手机 / 电脑扫码上传"
        serverTitleLabel.font = UIFont.systemFont(ofSize: 28, weight: .heavy)
        serverTitleLabel.textColor = theme.primaryTextColor

        serverURLLabel.translatesAutoresizingMaskIntoConstraints = false
        serverURLLabel.font = UIFont.monospacedSystemFont(ofSize: 21, weight: .bold)
        serverURLLabel.textColor = theme.accentColor
        serverURLLabel.numberOfLines = 1
        serverURLLabel.adjustsFontSizeToFitWidth = true
        serverURLLabel.minimumScaleFactor = 0.72

        guideLabel.translatesAutoresizingMaskIntoConstraints = false
        guideLabel.text = "手机连接同一 Wi-Fi，用相机扫码或浏览器打开上方网址，即可向电视发送照片或视频。"
        guideLabel.font = UIFont.systemFont(ofSize: 20, weight: .regular)
        guideLabel.textColor = theme.secondaryTextColor
        guideLabel.numberOfLines = 3

        capabilityLabel.translatesAutoresizingMaskIntoConstraints = false
        capabilityLabel.font = UIFont.systemFont(ofSize: 19, weight: .semibold)
        capabilityLabel.numberOfLines = 3

        refreshServerButton.onSelect = { [weak self] in
            self?.onRestartServerTapped?()
        }

        rightHeaderLabel.translatesAutoresizingMaskIntoConstraints = false
        rightHeaderLabel.text = "我的媒体库（点选任意卡片即可设为桌面或加入轮播）"
        rightHeaderLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        rightHeaderLabel.textColor = theme.primaryTextColor

        emptyHintLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyHintLabel.text = "还没有自己添加的图片或视频。\n用手机扫描左侧二维码上传，或点顶部「填图片链接」「填视频链接」「试用内置动态视频」。"
        emptyHintLabel.font = UIFont.systemFont(ofSize: 22, weight: .medium)
        emptyHintLabel.textColor = theme.secondaryTextColor
        emptyHintLabel.textAlignment = .center
        emptyHintLabel.numberOfLines = 4

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = theme.transparentColor
        collectionView.clipsToBounds = false
        collectionView.remembersLastFocusedIndexPath = true
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(
            THLTVTopShelfItemCardCell.self,
            forCellWithReuseIdentifier: THLTVTopShelfItemCardCell.reuseIdentifier
        )

        addSubview(leftPanel)
        leftPanel.addSubview(qrCard)
        qrCard.addSubview(qrImageView)
        leftPanel.addSubview(serverTitleLabel)
        leftPanel.addSubview(serverURLLabel)
        leftPanel.addSubview(guideLabel)
        leftPanel.addSubview(capabilityLabel)
        leftPanel.addSubview(refreshServerButton)

        addSubview(rightHeaderLabel)
        addSubview(collectionView)
        addSubview(emptyHintLabel)

        let horizontalInset = THLTVTopShelfLayoutMetrics.pageHorizontalInset
        NSLayoutConstraint.activate([
            leftPanel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            leftPanel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: horizontalInset),
            leftPanel.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -24),
            leftPanel.widthAnchor.constraint(equalToConstant: 540),

            qrCard.topAnchor.constraint(equalTo: leftPanel.topAnchor, constant: 24),
            qrCard.leadingAnchor.constraint(equalTo: leftPanel.leadingAnchor, constant: 24),
            qrCard.widthAnchor.constraint(equalToConstant: 216),
            qrCard.heightAnchor.constraint(equalToConstant: 216),

            qrImageView.topAnchor.constraint(equalTo: qrCard.topAnchor, constant: 12),
            qrImageView.leadingAnchor.constraint(equalTo: qrCard.leadingAnchor, constant: 12),
            qrImageView.trailingAnchor.constraint(equalTo: qrCard.trailingAnchor, constant: -12),
            qrImageView.bottomAnchor.constraint(equalTo: qrCard.bottomAnchor, constant: -12),

            serverTitleLabel.topAnchor.constraint(equalTo: qrCard.topAnchor, constant: 8),
            serverTitleLabel.leadingAnchor.constraint(equalTo: qrCard.trailingAnchor, constant: 20),
            serverTitleLabel.trailingAnchor.constraint(equalTo: leftPanel.trailingAnchor, constant: -24),

            serverURLLabel.topAnchor.constraint(equalTo: serverTitleLabel.bottomAnchor, constant: 14),
            serverURLLabel.leadingAnchor.constraint(equalTo: serverTitleLabel.leadingAnchor),
            serverURLLabel.trailingAnchor.constraint(equalTo: leftPanel.trailingAnchor, constant: -24),

            guideLabel.topAnchor.constraint(equalTo: qrCard.bottomAnchor, constant: 20),
            guideLabel.leadingAnchor.constraint(equalTo: leftPanel.leadingAnchor, constant: 24),
            guideLabel.trailingAnchor.constraint(equalTo: leftPanel.trailingAnchor, constant: -24),

            capabilityLabel.topAnchor.constraint(equalTo: guideLabel.bottomAnchor, constant: 14),
            capabilityLabel.leadingAnchor.constraint(equalTo: leftPanel.leadingAnchor, constant: 24),
            capabilityLabel.trailingAnchor.constraint(equalTo: leftPanel.trailingAnchor, constant: -24),

            refreshServerButton.topAnchor.constraint(equalTo: capabilityLabel.bottomAnchor, constant: 20),
            refreshServerButton.leadingAnchor.constraint(equalTo: leftPanel.leadingAnchor, constant: 24),
            refreshServerButton.bottomAnchor.constraint(equalTo: leftPanel.bottomAnchor, constant: -24),

            rightHeaderLabel.topAnchor.constraint(equalTo: topAnchor, constant: 18),
            rightHeaderLabel.leadingAnchor.constraint(equalTo: leftPanel.trailingAnchor, constant: 36),
            rightHeaderLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -horizontalInset),

            collectionView.topAnchor.constraint(equalTo: rightHeaderLabel.bottomAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: leftPanel.trailingAnchor, constant: 12),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -40),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor),

            emptyHintLabel.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            emptyHintLabel.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor),
            emptyHintLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 780)
        ])
    }
}
