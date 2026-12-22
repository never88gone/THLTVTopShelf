import UIKit

/// Main tvOS Top Shelf configurator with top style tabs, multi-item carousel selection,
/// local/remote image & video upload, and customizable card entry actions.
public final class THLTVTopShelfViewController: UIViewController {
    private let viewModel: THLTVTopShelfPickerViewModel
    private let theme: THLTVTopShelfTheme
    private let headerBar: THLTVTopShelfHeaderBarView
    private let topTabsBar: THLTVTopShelfTopTabsBarView
    private let carouselPreviewView: THLTVTopShelfCarouselPreviewView
    private let collectionView: UICollectionView
    private let uploadPanelView: THLTVTopShelfUploadPanelView
    private let flowLayout = UICollectionViewFlowLayout()
    private var collectionTopBelowPreview: NSLayoutConstraint?
    private var collectionTopBelowTabs: NSLayoutConstraint?
    private var uploadServer: THLTVTopShelfUploadServer?

    public init(configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()) {
        self.viewModel = THLTVTopShelfPickerViewModel(configuration: configuration)
        self.theme = configuration.theme
        self.headerBar = THLTVTopShelfHeaderBarView(
            title: configuration.pageTitle,
            subtitle: configuration.pageSubtitle,
            theme: configuration.theme
        )
        self.topTabsBar = THLTVTopShelfTopTabsBarView(theme: configuration.theme)
        self.carouselPreviewView = THLTVTopShelfCarouselPreviewView(theme: configuration.theme)
        self.uploadPanelView = THLTVTopShelfUploadPanelView(theme: configuration.theme)

        self.flowLayout.scrollDirection = .vertical
        self.flowLayout.itemSize = THLTVTopShelfLayoutMetrics.topShelfGridCardSize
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

    deinit {
        uploadServer?.stop()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        bindInteractions()
        refreshUI()
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        uploadServer?.stop()
    }

    private func setupViews() {
        view.backgroundColor = theme.backgroundColor

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = theme.transparentColor
        collectionView.clipsToBounds = true
        collectionView.remembersLastFocusedIndexPath = true
        collectionView.register(
            THLTVTopShelfItemCardCell.self,
            forCellWithReuseIdentifier: THLTVTopShelfItemCardCell.reuseIdentifier
        )
        collectionView.dataSource = self
        collectionView.delegate = self

        uploadPanelView.isHidden = true

        view.addSubview(headerBar)
        view.addSubview(topTabsBar)
        view.addSubview(carouselPreviewView)
        view.addSubview(collectionView)
        view.addSubview(uploadPanelView)
        view.bringSubviewToFront(headerBar)

        let topBelowPreview = collectionView.topAnchor.constraint(equalTo: carouselPreviewView.bottomAnchor, constant: 2)
        let topBelowTabs = collectionView.topAnchor.constraint(equalTo: topTabsBar.bottomAnchor, constant: 4)
        self.collectionTopBelowPreview = topBelowPreview
        self.collectionTopBelowTabs = topBelowTabs

        NSLayoutConstraint.activate([
            headerBar.topAnchor.constraint(equalTo: view.topAnchor),
            headerBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            topTabsBar.topAnchor.constraint(equalTo: headerBar.bottomAnchor, constant: 4),
            topTabsBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topTabsBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            carouselPreviewView.topAnchor.constraint(equalTo: topTabsBar.bottomAnchor, constant: 6),
            carouselPreviewView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            carouselPreviewView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            topBelowPreview,
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            uploadPanelView.topAnchor.constraint(equalTo: topTabsBar.bottomAnchor, constant: 4),
            uploadPanelView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            uploadPanelView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            uploadPanelView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func bindInteractions() {
        viewModel.onStateChanged = { [weak self] in
            self?.refreshUI()
        }
        viewModel.onStatusMessage = { [weak self] message in
            self?.headerBar.showStatusMessage(message)
        }

        topTabsBar.onTabSelected = { [weak self] tab in
            guard let self else { return }
            self.viewModel.switchTab(tab)
            if tab == .upload {
                self.startUploadServerIfNeeded()
            }
        }
        topTabsBar.onCarouselModeSelected = { [weak self] mode in
            self?.viewModel.updateCarouselMode(mode)
        }
        topTabsBar.onImageShapeSelected = { [weak self] shape in
            self?.viewModel.updateImageShape(shape)
        }
        topTabsBar.onToggleEntryAction = { [weak self] in
            self?.viewModel.toggleEntryEnabled()
        }
        topTabsBar.onToggleSectionGrouping = { [weak self] in
            self?.viewModel.toggleSectionGrouping()
        }
        topTabsBar.onOpenEntryConfig = { [weak self] in
            self?.presentEntryConfigModal()
        }
        topTabsBar.onResetSelection = { [weak self] in
            self?.viewModel.keepOnlyFirstSelected()
        }
        topTabsBar.onAddRemoteImageURL = { [weak self] in
            self?.presentRemoteURLAlert(kind: .image)
        }
        topTabsBar.onAddRemoteVideoURL = { [weak self] in
            self?.presentRemoteURLAlert(kind: .video)
        }
        topTabsBar.onImportSampleVideo = { [weak self] in
            self?.importSampleVideoCarousel()
        }
        topTabsBar.onRestoreCustom = { [weak self] in
            self?.viewModel.switchTab(.carousel)
        }

        uploadPanelView.onRestartServerTapped = { [weak self] in
            self?.restartUploadServer()
        }
        uploadPanelView.onItemActivated = { [weak self] item in
            self?.presentUploadedItemActions(item)
        }
    }

    private func refreshUI() {
        updateHeaderStatusText()
        topTabsBar.updateState(
            activeTab: viewModel.activeTab,
            carouselMode: viewModel.carouselMode,
            imageShape: viewModel.selectedImageShape,
            sectionGroupingEnabled: viewModel.sectionGroupingEnabled,
            entryEnabled: viewModel.entryConfig.enabled,
            selectedCount: viewModel.selectedOrderItems.count
        )

        let showingUpload = (viewModel.activeTab == .upload)
        let showingPreview = (!showingUpload && viewModel.activeTab != .appOriginal)
        carouselPreviewView.isHidden = !showingPreview
        collectionTopBelowPreview?.isActive = showingPreview
        collectionTopBelowTabs?.isActive = !showingPreview
        uploadPanelView.isHidden = !showingUpload
        collectionView.isHidden = showingUpload

        if showingPreview {
            carouselPreviewView.updatePreview(
                style: viewModel.selectedStyle,
                carouselMode: viewModel.carouselMode,
                imageShape: viewModel.selectedImageShape,
                sectionTitle: viewModel.sectionTitle,
                sectionGroupingEnabled: viewModel.sectionGroupingEnabled,
                entryConfig: viewModel.entryConfig,
                items: viewModel.selectedOrderItems,
                localImageResolver: { [weak self] item in
                    self?.viewModel.localPreviewImageURL(for: item)
                }
            )
        }

        if showingUpload {
            startUploadServerIfNeeded()
            uploadPanelView.updateContent(
                serverURL: uploadServer?.serverURLString,
                hasAppGroupContainer: viewModel.mediaStore.hasAppGroupContainer,
                items: viewModel.uploadedItems,
                selectedOrderMap: viewModel.selectionOrderMap(),
                localImageResolver: { [weak self] item in
                    self?.viewModel.localPreviewImageURL(for: item)
                }
            )
        } else {
            let targetSize: CGSize
            if viewModel.activeTab == .sectioned {
                targetSize = THLTVTopShelfLayoutMetrics.itemCardSize(for: viewModel.selectedImageShape)
            } else {
                targetSize = THLTVTopShelfLayoutMetrics.topShelfGridCardSize
            }
            if flowLayout.itemSize != targetSize {
                flowLayout.itemSize = targetSize
                flowLayout.invalidateLayout()
            }
            collectionView.reloadData()
        }
    }

    private func updateHeaderStatusText() {
        if viewModel.isUsingAppOriginal {
            headerBar.updateActiveStatusText("App 默认桌面")
            return
        }
        let selectedTags: [String] = viewModel.selectedOrderItems.map { item in
            if let gridIndex = viewModel.availableItems.firstIndex(where: { $0.id == item.id }) {
                return String(format: "#%02d", gridIndex + 1)
            }
            return item.title
        }
        if selectedTags.isEmpty {
            headerBar.updateActiveStatusText("\(viewModel.selectedStyle.displayName) · #01")
        } else if selectedTags.count > 1 {
            let previewTags = selectedTags.prefix(3).joined(separator: ", ")
            let suffix = selectedTags.count > 3 ? " 等 \(selectedTags.count) 项" : "（共 \(selectedTags.count) 项）"
            headerBar.updateActiveStatusText("\(viewModel.selectedStyle.displayName) · \(previewTags)\(suffix)")
        } else {
            headerBar.updateActiveStatusText("\(viewModel.selectedStyle.displayName) · \(selectedTags[0])")
        }
    }

    private func startUploadServerIfNeeded() {
        if uploadServer == nil {
            let appName = viewModel.configuration.appDisplayName ?? "THLTVTopShelf"
            let server = THLTVTopShelfUploadServer(
                appName: appName,
                supportsLocalFiles: viewModel.mediaStore.hasAppGroupContainer
            )
            server.onImageUploaded = { [weak self] data, fileName, title in
                self?.viewModel.handleUploadedImage(data: data, fileName: fileName, title: title)
            }
            server.onVideoUploaded = { [weak self] tempURL, fileName, title in
                self?.viewModel.handleUploadedVideo(tempFileURL: tempURL, fileName: fileName, title: title)
            }
            server.onRemoteURLSubmitted = { [weak self] kind, mediaURL, posterURL, title in
                self?.viewModel.addRemoteMedia(kind: kind, mediaURL: mediaURL, posterURL: posterURL, title: title)
            }
            server.onDebugRequested = { [weak self] in
                guard let self else { return "deallocated" }
                var lines: [String] = []
                lines.append("style=\(self.viewModel.selectedStyle.rawValue) hasAppGroup=\(self.viewModel.mediaStore.hasAppGroupContainer)")
                lines.append("selected(\(self.viewModel.selectedOrderItems.count)): \(self.viewModel.selectedOrderItems.map { "\($0.id):\($0.mediaKind.rawValue):img=\($0.cachedImageFileName ?? $0.imageURLString ?? "nil"):vid=\($0.cachedVideoFileName ?? $0.videoURLString ?? "nil")" }.joined(separator: "; "))")
                for up in self.viewModel.uploadedItems {
                    let imgLen = up.cachedImageFileName.flatMap { self.viewModel.mediaStore.loadMediaData(forFileName: $0)?.count } ?? -1
                    let vidLen = up.cachedVideoFileName.flatMap { self.viewModel.mediaStore.loadMediaData(forFileName: $0)?.count } ?? -1
                    lines.append("uploaded: id=\(up.id) title=\(up.title) kind=\(up.mediaKind.rawValue) imgFile=\(up.cachedImageFileName ?? "nil")(\(imgLen)B) vidFile=\(up.cachedVideoFileName ?? "nil")(\(vidLen)B) imgURL=\(up.imageURLString ?? "nil") vidURL=\(up.videoURLString ?? "nil")")
                }
                if let group = self.viewModel.configuration.keychainAccessGroup, !group.isEmpty {
                    let kc = THLTVTopShelfKeychainStore(accessGroup: group)
                    if let d = kc.loadData(forKey: "\(self.viewModel.configuration.storageKey).ext_diag"),
                       let str = String(data: d, encoding: .utf8) {
                        lines.append("--- EXT_DIAG ---\n\(str)")
                    } else {
                        lines.append("--- EXT_DIAG: none ---")
                    }
                    if let h = kc.loadData(forKey: "\(self.viewModel.configuration.storageKey).ext_hits"),
                       let hStr = String(data: h, encoding: .utf8) {
                        lines.append("--- EXT_HITS ---\n\(hStr)")
                    } else {
                        lines.append("--- EXT_HITS: none ---")
                    }
                }
                return lines.joined(separator: "\n")
            }
            uploadServer = server
        }
        if uploadServer?.port == 0 {
            _ = uploadServer?.start()
        }
    }

    private func restartUploadServer() {
        uploadServer?.stop()
        uploadServer = nil
        startUploadServerIfNeeded()
        refreshUI()
        if let url = uploadServer?.serverURLString {
            headerBar.showStatusMessage("上传服务已就绪：\(url)")
        } else {
            headerBar.showStatusMessage("未检测到可用局域网地址，可使用链接添加")
        }
    }

    private func presentEntryConfigModal() {
        let editor = THLTVTopShelfEntryConfigViewController(
            entryConfig: viewModel.entryConfig,
            sectionTitle: viewModel.sectionTitle,
            carouselMode: viewModel.carouselMode,
            theme: theme
        )
        editor.onSave = { [weak self] newEntry, newSectionTitle, newMode in
            self?.viewModel.updateEntryConfig(
                newEntry,
                sectionTitle: newSectionTitle,
                carouselMode: newMode
            )
        }
        present(editor, animated: true)
    }

    private func presentRemoteURLAlert(kind: THLTVTopShelfMediaKind) {
        let isVideo = (kind == .video)
        let alert = UIAlertController(
            title: isVideo ? "添加网络视频" : "添加网络图片",
            message: isVideo ? "输入 MP4 / HLS 视频链接（封面图可选）" : "输入 HTTP / HTTPS 图片链接",
            preferredStyle: .alert
        )
        alert.addTextField { field in
            field.placeholder = "标题（可选，如：精选片花）"
        }
        alert.addTextField { field in
            field.placeholder = isVideo ? "https://.../preview.mp4" : "https://.../banner.jpg"
        }
        if isVideo {
            alert.addTextField { field in
                field.placeholder = "视频封面图 URL（可选）"
            }
        }
        alert.addAction(UIAlertAction(title: "添加并加入媒体库", style: .default) { [weak self] _ in
            let title = alert.textFields?[0].text ?? ""
            let url = alert.textFields?[1].text ?? ""
            let poster = isVideo ? alert.textFields?[2].text : nil
            if let added = self?.viewModel.addRemoteMedia(
                kind: kind,
                mediaURL: url,
                posterURL: poster,
                title: title
            ) {
                if isVideo {
                    self?.viewModel.addToCarouselAndSave(added)
                } else {
                    self?.viewModel.selectSingleItemAndSave(added)
                }
            }
        })
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(alert, animated: true)
    }

    private func importSampleVideoCarousel() {
        viewModel.addBundledSampleVideoCarousel()
    }

    private func presentUploadedItemActions(_ item: THLTVTopShelfItem) {
        let isVideo = (item.mediaKind == .video)
        let isLocalUploadedVideo = isVideo && !(item.cachedVideoFileName?.isEmpty ?? true) && (item.videoURLString?.isEmpty ?? true)
        let needsAppGroupNotice = isLocalUploadedVideo && !viewModel.mediaStore.hasAppGroupContainer
        let alertMessage: String
        if needsAppGroupNotice {
            alertMessage = "提示：本地上传的视频在电视桌面会显示其封面画面；如需在电视桌面直接播放动态视频，请使用「填视频链接」或内置动态视频。"
        } else if isVideo {
            alertMessage = "自定义视频（自动使用全屏轮播样式播放）"
        } else {
            alertMessage = "自定义图片"
        }
        let alert = UIAlertController(
            title: item.title,
            message: alertMessage,
            preferredStyle: .actionSheet
        )
        let singleTitle = isVideo ? "单独设为全屏视频轮播" : "单独设为桌面封面"
        alert.addAction(UIAlertAction(title: singleTitle, style: .default) { [weak self] _ in
            self?.viewModel.selectSingleItemAndSave(item, preferStyle: isVideo ? .carousel : nil)
        })
        alert.addAction(UIAlertAction(title: "添加到多图 / 视频轮播", style: .default) { [weak self] _ in
            self?.viewModel.addToCarouselAndSave(item)
        })
        alert.addAction(UIAlertAction(title: "删除该媒体", style: .destructive) { [weak self] _ in
            self?.viewModel.deleteUploadedItem(id: item.id)
        })
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(alert, animated: true)
    }
}

extension THLTVTopShelfViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    public func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        if viewModel.activeTab == .appOriginal {
            return 1
        }
        return viewModel.availableItems.count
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

        if viewModel.activeTab == .appOriginal {
            cell.configureAppOriginal(
                appDisplayName: viewModel.configuration.appDisplayName,
                previewImageName: viewModel.configuration.originalTopShelfPreviewImageName,
                isSelected: viewModel.isUsingAppOriginal,
                theme: theme
            )
            return cell
        }

        let item = viewModel.availableItems[indexPath.item]
        let order = viewModel.selectionOrder(for: item.id)
        let renderSize = CGSize(width: flowLayout.itemSize.width * 2, height: flowLayout.itemSize.height * 2)
        cell.configure(
            item: item,
            indexNumber: indexPath.item + 1,
            isSelected: order != nil,
            selectionOrder: order,
            localImageURL: viewModel.localPreviewImageURL(for: item),
            renderSize: renderSize,
            theme: theme
        )
        return cell
    }

    public func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        if viewModel.activeTab == .appOriginal {
            viewModel.selectAppOriginalAndSave()
            return
        }
        let item = viewModel.availableItems[indexPath.item]
        viewModel.toggleItemInCarouselOrSelection(item)
    }
}
