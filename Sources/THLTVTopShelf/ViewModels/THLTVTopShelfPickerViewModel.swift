import Foundation

/// ViewModel managing top-tab Top Shelf styles, multi-item carousel ordering,
/// card entry customization, and local/remote uploaded images and videos.
public final class THLTVTopShelfPickerViewModel {
    public let configuration: THLTVTopShelfConfiguration
    public let storage: THLTVTopShelfStorage
    public let catalog: THLTVTopShelfBuiltInCatalog

    public private(set) var availableItems: [THLTVTopShelfItem] = []
    public private(set) var uploadedItems: [THLTVTopShelfItem] = []
    public private(set) var activeTab: THLTVTopShelfTab
    public private(set) var selectedStyle: THLTVTopShelfStyle
    public private(set) var selectedImageShape: THLTVTopShelfImageShape
    public private(set) var carouselMode: THLTVTopShelfCarouselMode
    public private(set) var sectionGroupingEnabled: Bool = false
    public private(set) var entryConfig: THLTVTopShelfEntryConfig
    public private(set) var sectionTitle: String
    public private(set) var selectedOrderItems: [THLTVTopShelfItem] = []
    public private(set) var isUsingAppOriginal: Bool = false

    public var onStateChanged: (() -> Void)?
    public var onStatusMessage: ((String) -> Void)?

    public var selectedItemID: String? {
        guard !isUsingAppOriginal else { return nil }
        return selectedOrderItems.first?.id
    }

    public var selectedItems: [THLTVTopShelfItem] {
        isUsingAppOriginal ? [] : selectedOrderItems
    }

    public var mediaStore: THLTVTopShelfMediaStore {
        storage.mediaStore
    }

    public init(
        configuration: THLTVTopShelfConfiguration,
        catalog: THLTVTopShelfBuiltInCatalog = THLTVTopShelfBuiltInCatalog()
    ) {
        self.configuration = configuration
        self.catalog = catalog
        let initialStyle = (configuration.defaultStyle == .appOriginal) ? .carousel : configuration.defaultStyle
        self.selectedStyle = initialStyle
        self.activeTab = THLTVTopShelfTab.fromStyle(initialStyle)
        self.selectedImageShape = configuration.defaultImageShape
        self.carouselMode = .pure
        self.entryConfig = THLTVTopShelfEntryConfig()
        self.sectionTitle = configuration.defaultSectionTitle
        self.storage = THLTVTopShelfStorage(
            appGroupIdentifier: configuration.appGroupIdentifier,
            keychainAccessGroup: configuration.keychainAccessGroup,
            storageKey: configuration.storageKey
        )

        reloadCatalogItems()
        loadInitialSelection()
        if let initialTab = configuration.initialTab {
            switch initialTab {
            case .upload:
                activeTab = .upload
            case .carousel, .inset, .sectioned, .appOriginal:
                _ = switchTab(initialTab)
            }
        }
    }

    /// Switches the top tab and immediately persists style updates for style tabs.
    @discardableResult
    public func switchTab(_ tab: THLTVTopShelfTab) -> THLTVTopShelfSelection? {
        activeTab = tab
        switch tab {
        case .carousel:
            selectedStyle = .carousel
            isUsingAppOriginal = false
            ensureAtLeastOneSelectedItem()
            return saveCurrentSelection(message: "轮播样式：全屏切换（\(carouselMode.displayName)）")
        case .inset:
            selectedStyle = .inset
            isUsingAppOriginal = false
            ensureAtLeastOneSelectedItem()
            return saveCurrentSelection(message: "轮播样式：卡片切换")
        case .sectioned:
            selectedStyle = .sectioned
            isUsingAppOriginal = false
            ensureAtLeastOneSelectedItem()
            return saveCurrentSelection(message: "轮播样式：分栏切换 · \(selectedImageShape.displayName)")
        case .upload:
            onStateChanged?()
            return nil
        case .appOriginal:
            return selectAppOriginalAndSave()
        }
    }

    /// Updates the carousel display mode (pure / actions / details) and saves.
    @discardableResult
    public func updateCarouselMode(_ mode: THLTVTopShelfCarouselMode) -> THLTVTopShelfSelection {
        carouselMode = mode
        entryConfig.enabled = (mode != .pure)
        selectedStyle = .carousel
        activeTab = .carousel
        isUsingAppOriginal = false
        ensureAtLeastOneSelectedItem()
        return saveCurrentSelection(message: "轮播样式已更新为「\(mode.displayName)」")
    }

    /// Updates the sectioned card aspect ratio (`hdtv`, `poster`, `square`) and saves.
    @discardableResult
    public func updateImageShape(_ shape: THLTVTopShelfImageShape) -> THLTVTopShelfSelection {
        selectedImageShape = shape
        selectedStyle = .sectioned
        activeTab = .sectioned
        isUsingAppOriginal = false
        ensureAtLeastOneSelectedItem()
        return saveCurrentSelection(message: "分栏卡片比例已切换为「\(shape.displayName)」")
    }

    /// Toggles grouped sections vs merged single row in sectioned style and saves.
    @discardableResult
    public func toggleSectionGrouping() -> THLTVTopShelfSelection {
        sectionGroupingEnabled.toggle()
        selectedStyle = .sectioned
        activeTab = .sectioned
        isUsingAppOriginal = false
        ensureAtLeastOneSelectedItem()
        let text = sectionGroupingEnabled ? "已开启按分类分栏展示" : "已切换为合并单栏横向展示"
        return saveCurrentSelection(message: text)
    }

    /// Toggles custom card entry actions on or off and saves.
    @discardableResult
    public func toggleEntryEnabled() -> THLTVTopShelfSelection {
        entryConfig.enabled.toggle()
        isUsingAppOriginal = false
        ensureAtLeastOneSelectedItem()
        let text = entryConfig.enabled ? "已开启显示标题与点击跳转" : "已恢复按所选条目默认样式展示"
        return saveCurrentSelection(message: text)
    }

    /// Applies updated card entry configuration, section title, and carousel mode.
    @discardableResult
    public func updateEntryConfig(
        _ config: THLTVTopShelfEntryConfig,
        sectionTitle: String,
        carouselMode: THLTVTopShelfCarouselMode
    ) -> THLTVTopShelfSelection {
        self.entryConfig = config
        self.sectionTitle = sectionTitle
        self.carouselMode = carouselMode
        self.isUsingAppOriginal = false
        ensureAtLeastOneSelectedItem()
        return saveCurrentSelection(message: "已保存显示文字与点击跳转设置")
    }

    /// Toggles an item inside the active multi-item selection list (supports multi-item carousel).
    @discardableResult
    public func toggleItemInCarouselOrSelection(_ item: THLTVTopShelfItem) -> THLTVTopShelfSelection {
        if activeTab == .appOriginal {
            activeTab = THLTVTopShelfTab.fromStyle(selectedStyle)
        }
        isUsingAppOriginal = false

        if let existingIndex = selectedOrderItems.firstIndex(where: { $0.id == item.id }) {
            if selectedOrderItems.count > 1 {
                selectedOrderItems.remove(at: existingIndex)
                return saveCurrentSelection(message: "已从当前序列移除「\(item.title)」（剩余 \(selectedOrderItems.count) 项）")
            } else {
                if item.mediaKind == .video && selectedStyle != .carousel {
                    selectedStyle = .carousel
                    activeTab = .carousel
                    return saveCurrentSelection(message: "已切换为「全屏轮播」以支持视频播放")
                }
                return saveCurrentSelection(message: "已保持「\(item.title)」；点击其他卡片可累加组成轮播")
            }
        }

        if selectedOrderItems.count >= configuration.maxSelectedItems {
            onStatusMessage?("最多支持同时选择 \(configuration.maxSelectedItems) 项组成轮播")
            onStateChanged?()
            return buildSelectionSnapshot()
        }

        selectedOrderItems.append(item)
        var switchedForVideo = false
        if item.mediaKind == .video && selectedStyle != .carousel {
            selectedStyle = .carousel
            activeTab = .carousel
            switchedForVideo = true
        }
        let msg: String
        if switchedForVideo {
            msg = "已自动切换至全屏轮播并加入视频「\(item.title)」"
        } else if selectedOrderItems.count > 1 {
            msg = "已加入轮播第 \(selectedOrderItems.count) 位：「\(item.title)」"
        } else {
            msg = "已保存「\(item.title)」为当前 Top Shelf"
        }
        return saveCurrentSelection(message: msg)
    }

    /// Replaces current selection with a single item (e.g. "Set as Top Shelf" from uploaded gallery).
    @discardableResult
    public func selectSingleItemAndSave(
        _ item: THLTVTopShelfItem,
        preferStyle: THLTVTopShelfStyle? = nil
    ) -> THLTVTopShelfSelection {
        isUsingAppOriginal = false
        if let preferStyle, preferStyle != .appOriginal {
            selectedStyle = preferStyle
        } else if item.mediaKind == .video || selectedStyle == .appOriginal {
            selectedStyle = .carousel
        }
        activeTab = THLTVTopShelfTab.fromStyle(selectedStyle)
        selectedOrderItems = [item]
        return saveCurrentSelection(message: "已将「\(item.title)」设为当前 Top Shelf")
    }

    /// Adds an uploaded item into the multi-item carousel and saves.
    @discardableResult
    public func addToCarouselAndSave(_ item: THLTVTopShelfItem) -> THLTVTopShelfSelection {
        isUsingAppOriginal = false
        selectedStyle = .carousel
        activeTab = .carousel
        if !selectedOrderItems.contains(where: { $0.id == item.id }) {
            if selectedOrderItems.count >= configuration.maxSelectedItems {
                selectedOrderItems.removeLast()
            }
            selectedOrderItems.append(item)
        }
        return saveCurrentSelection(message: "已将「\(item.title)」加入全屏轮播（共 \(selectedOrderItems.count) 项）")
    }

    /// Creates and activates a built-in bundled MP4 sample video item guaranteed to play offline.
    @discardableResult
    public func addBundledSampleVideoCarousel() -> THLTVTopShelfSelection {
        let sampleItem = THLTVTopShelfItem(
            id: "builtin.sample.video",
            title: "糖葫芦流光动态视频",
            subtitle: "内置 MP4 动态轮播片花（离线免网络即时播放）",
            badge: "视频轮播",
            category: "精选视频",
            mediaKind: .video,
            bundledImageName: "ts_full_thlglass.jpg",
            bundledVideoName: "ts_sample_video.mp4",
            artworkStyle: .cyberNeon,
            symbolName: "play.rectangle.fill",
            deepLinkPath: "sample/video",
            playActionPath: "play/sample_video",
            isBuiltIn: true
        )
        return addToCarouselAndSave(sampleItem)
    }

    /// Trims multi-item selection back to the first selected item.
    @discardableResult
    public func keepOnlyFirstSelected() -> THLTVTopShelfSelection {
        if let first = selectedOrderItems.first {
            selectedOrderItems = [first]
        }
        return saveCurrentSelection(message: "已精简为单张展示（如需多图轮播可继续点击卡片）")
    }

    /// Immediately selects and saves the host app's original Top Shelf mode.
    @discardableResult
    public func selectAppOriginalAndSave() -> THLTVTopShelfSelection {
        isUsingAppOriginal = true
        activeTab = .appOriginal

        let draft = THLTVTopShelfSelection(
            style: .appOriginal,
            imageShape: selectedImageShape,
            sectionTitle: sectionTitle,
            selectedItemIDs: [],
            selectedItems: [],
            selectedPresetID: "preset.app_original",
            carouselMode: carouselMode,
            sectionGroupingEnabled: sectionGroupingEnabled,
            entryConfig: entryConfig,
            updatedAt: Date()
        )
        let saved = storage.saveSelection(draft, theme: configuration.theme, notifySystem: true)
        configuration.onSelectionSaved?(saved)
        onStateChanged?()
        onStatusMessage?("已恢复使用 App 原本的默认桌面")
        return saved
    }

    /// Compatibility API preserving single-item selection behavior for callers and tests.
    @discardableResult
    public func selectItemAndSave(_ item: THLTVTopShelfItem) -> THLTVTopShelfSelection {
        let targetStyle = (configuration.defaultStyle == .appOriginal) ? .carousel : configuration.defaultStyle
        return selectSingleItemAndSave(item, preferStyle: targetStyle)
    }

    public func isItemSelected(_ itemID: String) -> Bool {
        !isUsingAppOriginal && selectedOrderItems.contains(where: { $0.id == itemID })
    }

    public func selectionOrder(for itemID: String) -> Int? {
        guard !isUsingAppOriginal,
              let idx = selectedOrderItems.firstIndex(where: { $0.id == itemID }) else {
            return nil
        }
        return idx + 1
    }

    public func selectionOrderMap() -> [String: Int] {
        guard !isUsingAppOriginal else { return [:] }
        var map: [String: Int] = [:]
        for (index, item) in selectedOrderItems.enumerated() {
            map[item.id] = index + 1
        }
        return map
    }

    public func localPreviewImageURL(for item: THLTVTopShelfItem) -> URL? {
        guard let cached = item.cachedImageFileName else { return nil }
        return mediaStore.fileURL(for: cached)
    }

    // MARK: - Uploaded Media Management

    @discardableResult
    public func handleUploadedImage(data: Data, fileName: String?, title: String) -> THLTVTopShelfItem? {
        guard let item = mediaStore.saveUploadedImage(
            data: data,
            title: title,
            originalFileName: fileName
        ) else {
            return nil
        }
        reloadCatalogItems()
        onStateChanged?()
        onStatusMessage?("已收到上传图片「\(item.title)」")
        return item
    }

    @discardableResult
    public func handleUploadedVideo(tempFileURL: URL, fileName: String?, title: String) -> THLTVTopShelfItem? {
        guard let item = mediaStore.saveUploadedVideo(
            from: tempFileURL,
            title: title,
            originalFileName: fileName,
            theme: configuration.theme
        ) else {
            return nil
        }
        reloadCatalogItems()
        onStateChanged?()
        onStatusMessage?("已收到上传视频「\(item.title)」")
        return item
    }

    @discardableResult
    public func addRemoteMedia(
        kind: THLTVTopShelfMediaKind,
        mediaURL: String,
        posterURL: String?,
        title: String
    ) -> THLTVTopShelfItem? {
        guard let item = mediaStore.addRemoteMedia(
            kind: kind,
            mediaURLString: mediaURL,
            posterURLString: posterURL,
            title: title
        ) else {
            onStatusMessage?("请输入有效的 HTTP/HTTPS 图片或视频链接")
            return nil
        }
        reloadCatalogItems()
        onStateChanged?()
        onStatusMessage?("已添加「\(item.title)」到媒体库")
        return item
    }

    public func deleteUploadedItem(id: String) {
        mediaStore.deleteUploadedItem(id: id)
        selectedOrderItems.removeAll { $0.id == id }
        reloadCatalogItems()
        if !isUsingAppOriginal {
            ensureAtLeastOneSelectedItem()
            _ = saveCurrentSelection(message: "已删除上传媒体")
        } else {
            onStateChanged?()
            onStatusMessage?("已删除上传媒体")
        }
    }

    public func reloadCatalogItems() {
        var seenIDs = Set<String>()
        var combined: [THLTVTopShelfItem] = []

        uploadedItems = mediaStore.loadUploadedItems()
        for item in uploadedItems where seenIDs.insert(item.id).inserted {
            combined.append(item)
        }
        for item in configuration.customItems where seenIDs.insert(item.id).inserted {
            combined.append(item)
        }
        for preset in configuration.customPresets {
            for item in preset.items where seenIDs.insert(item.id).inserted {
                combined.append(item)
            }
        }
        if configuration.includeBuiltInPresets {
            let hasAppGroup = mediaStore.hasAppGroupContainer
            let builtIn = catalog.allBuiltInItems(
                appDisplayName: configuration.appDisplayName,
                urlScheme: configuration.urlScheme
            )
            for item in builtIn where seenIDs.insert(item.id).inserted {
                let hasDirectMedia = !(item.bundledImageName?.isEmpty ?? true) || !(item.imageURLString?.isEmpty ?? true)
                let isLiveClock = (item.artworkStyle?.isClockTheme == true)
                if hasAppGroup || hasDirectMedia || isLiveClock {
                    combined.append(item)
                }
            }
        }
        availableItems = combined
    }

    private func ensureAtLeastOneSelectedItem() {
        if selectedOrderItems.isEmpty, let first = availableItems.first {
            selectedOrderItems = [first]
        }
    }

    private func buildSelectionSnapshot() -> THLTVTopShelfSelection {
        THLTVTopShelfSelection(
            style: isUsingAppOriginal ? .appOriginal : selectedStyle,
            imageShape: selectedImageShape,
            sectionTitle: sectionTitle,
            selectedItemIDs: isUsingAppOriginal ? [] : selectedOrderItems.map(\.id),
            selectedItems: isUsingAppOriginal ? [] : selectedOrderItems,
            selectedPresetID: isUsingAppOriginal ? "preset.app_original" : nil,
            carouselMode: carouselMode,
            sectionGroupingEnabled: sectionGroupingEnabled,
            entryConfig: entryConfig,
            updatedAt: Date()
        )
    }

    private func saveCurrentSelection(message: String) -> THLTVTopShelfSelection {
        let draft = buildSelectionSnapshot()
        let saved = storage.saveSelection(draft, theme: configuration.theme, notifySystem: true)
        configuration.onSelectionSaved?(saved)
        onStateChanged?()
        onStatusMessage?(message)
        return saved
    }

    private func loadInitialSelection() {
        if let saved = storage.loadSelection() {
            selectedImageShape = saved.imageShape
            carouselMode = saved.carouselMode
            sectionGroupingEnabled = saved.sectionGroupingEnabled
            entryConfig = saved.entryConfig
            if !saved.sectionTitle.isEmpty {
                sectionTitle = saved.sectionTitle
            }
            if saved.style == .appOriginal {
                isUsingAppOriginal = true
                activeTab = .appOriginal
                selectedOrderItems = []
            } else {
                isUsingAppOriginal = false
                selectedStyle = saved.style
                activeTab = THLTVTopShelfTab.fromStyle(saved.style)
                let resolved = saved.selectedItems.compactMap { savedItem -> THLTVTopShelfItem? in
                    if let matched = availableItems.first(where: { $0.id == savedItem.id }) {
                        return matched
                    }
                    // Drop deprecated built-in IDs after upgrades instead of keeping ghost selections.
                    return savedItem.isBuiltIn ? nil : savedItem
                }
                selectedOrderItems = resolved.isEmpty ? Array(availableItems.prefix(1)) : resolved
            }
            return
        }

        isUsingAppOriginal = false
        if let first = availableItems.first {
            selectedOrderItems = [first]
        }
    }
}
