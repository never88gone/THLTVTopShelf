import Foundation

/// ViewModel managing the Top Shelf picker state, presets, item selection, and persistence.
public final class THLTVTopShelfPickerViewModel {
    public let configuration: THLTVTopShelfConfiguration
    public let storage: THLTVTopShelfStorage
    public let catalog: THLTVTopShelfBuiltInCatalog

    public private(set) var presets: [THLTVTopShelfPreset] = []
    public private(set) var availableItems: [THLTVTopShelfItem] = []
    public private(set) var categories: [String] = ["全部"]
    public private(set) var selectedCategory: String = "全部"
    public private(set) var selectedStyle: THLTVTopShelfStyle = .sectioned
    public private(set) var selectedImageShape: THLTVTopShelfImageShape = .hdtv
    public private(set) var sectionTitle: String
    public private(set) var selectedPresetID: String?
    public private(set) var selectedItems: [THLTVTopShelfItem] = []
    public private(set) var hasUnsavedChanges: Bool = false

    /// Items filtered by the currently selected category pill.
    public var filteredItems: [THLTVTopShelfItem] {
        guard selectedCategory != "全部" else {
            return availableItems
        }
        return availableItems.filter { $0.category == selectedCategory }
    }

    public var onStateChanged: (() -> Void)?
    public var onStatusMessage: ((String) -> Void)?

    public init(
        configuration: THLTVTopShelfConfiguration,
        catalog: THLTVTopShelfBuiltInCatalog = THLTVTopShelfBuiltInCatalog()
    ) {
        self.configuration = configuration
        self.catalog = catalog
        self.sectionTitle = configuration.defaultSectionTitle
        self.storage = THLTVTopShelfStorage(
            appGroupIdentifier: configuration.appGroupIdentifier,
            keychainAccessGroup: configuration.keychainAccessGroup,
            storageKey: configuration.storageKey
        )

        loadCatalogData()
        loadInitialSelection()
    }

    /// Returns 1-based selection order for a given item ID, or nil if not selected.
    public func selectionOrder(for itemID: String) -> Int? {
        guard let index = selectedItems.firstIndex(where: { $0.id == itemID }) else {
            return nil
        }
        return index + 1
    }

    /// Applies an entire preset (style, image shape, section title, and curated items).
    public func applyPreset(_ preset: THLTVTopShelfPreset) {
        selectedPresetID = preset.id
        selectedStyle = preset.style
        selectedImageShape = preset.imageShape
        sectionTitle = preset.sectionTitle
        if preset.style != .appOriginal {
            selectedItems = Array(preset.items.prefix(configuration.maxSelectedItems))
        }
        hasUnsavedChanges = true
        onStateChanged?()
        onStatusMessage?("已切换方案「\(preset.name)」，点击右上角保存即可应用到桌面")
    }

    /// Changes the active category filter for the content gallery.
    public func selectCategory(_ category: String) {
        guard selectedCategory != category else { return }
        selectedCategory = category
        onStateChanged?()
    }

    /// Changes the active Top Shelf display style.
    public func selectStyle(_ style: THLTVTopShelfStyle) {
        guard selectedStyle != style else { return }
        selectedStyle = style
        selectedPresetID = (style == .appOriginal) ? "preset.app_original" : nil
        if style != .appOriginal && selectedItems.isEmpty {
            let fallback = catalog.defaultSelection(
                appDisplayName: configuration.appDisplayName,
                urlScheme: configuration.urlScheme
            )
            selectedItems = Array(fallback.selectedItems.prefix(configuration.maxSelectedItems))
        }
        hasUnsavedChanges = true
        onStateChanged?()
    }

    /// Changes the active card aspect ratio (effective for Sectioned style).
    public func selectImageShape(_ shape: THLTVTopShelfImageShape) {
        guard selectedImageShape != shape else { return }
        selectedImageShape = shape
        selectedPresetID = nil
        hasUnsavedChanges = true
        onStateChanged?()
    }

    /// Toggles selection of a Top Shelf item while enforcing min 1 and max limit constraints.
    public func toggleItemSelection(_ item: THLTVTopShelfItem) {
        if selectedStyle == .appOriginal {
            selectedStyle = .inset
            selectedPresetID = nil
        }
        if let existingIndex = selectedItems.firstIndex(where: { $0.id == item.id }) {
            if selectedItems.count <= 1 {
                onStatusMessage?("至少需要保留 1 个展示内容")
                return
            }
            selectedItems.remove(at: existingIndex)
            selectedPresetID = nil
            hasUnsavedChanges = true
            onStateChanged?()
            return
        }

        if selectedItems.count >= configuration.maxSelectedItems {
            onStatusMessage?("最多可选择 \(configuration.maxSelectedItems) 个 Top Shelf 内容")
            return
        }

        selectedItems.append(item)
        selectedPresetID = nil
        hasUnsavedChanges = true
        onStateChanged?()
    }

    /// Resets configuration back to the default preset.
    public func resetToDefault() {
        if let firstCustomPreset = presets.first(where: { $0.style != .appOriginal }) ?? presets.first {
            applyPreset(firstCustomPreset)
            onStatusMessage?("已恢复默认方案，点击「保存并应用」即可生效")
            return
        }

        let fallback = catalog.defaultSelection(
            appDisplayName: configuration.appDisplayName,
            urlScheme: configuration.urlScheme
        )
        selectedStyle = fallback.style
        selectedImageShape = fallback.imageShape
        sectionTitle = configuration.defaultSectionTitle
        selectedItems = Array(fallback.selectedItems.prefix(configuration.maxSelectedItems))
        selectedPresetID = fallback.selectedPresetID
        hasUnsavedChanges = true
        onStateChanged?()
        onStatusMessage?("已恢复默认配置")
    }

    /// Persists the current selection to App Group storage and refreshes tvOS Top Shelf.
    @discardableResult
    public func saveSelection() -> THLTVTopShelfSelection {
        let draft = THLTVTopShelfSelection(
            style: selectedStyle,
            imageShape: selectedImageShape,
            sectionTitle: sectionTitle,
            selectedItemIDs: selectedItems.map(\.id),
            selectedItems: selectedItems,
            selectedPresetID: selectedPresetID,
            updatedAt: Date()
        )
        let saved = storage.saveSelection(draft, theme: configuration.theme, notifySystem: true)
        selectedItems = saved.selectedItems
        hasUnsavedChanges = false
        configuration.onSelectionSaved?(saved)
        onStateChanged?()
        onStatusMessage?("已保存到 Top Shelf，返回 Apple TV 主屏幕即可查看效果")
        return saved
    }

    private func loadCatalogData() {
        var combinedPresets = configuration.customPresets
        if configuration.includeBuiltInPresets {
            let builtInPresets = catalog.presets(
                appDisplayName: configuration.appDisplayName,
                urlScheme: configuration.urlScheme
            )
            combinedPresets.append(contentsOf: builtInPresets)
        }
        presets = combinedPresets

        var seenIDs = Set<String>()
        var combinedItems: [THLTVTopShelfItem] = []

        for item in configuration.customItems where seenIDs.insert(item.id).inserted {
            combinedItems.append(item)
        }
        for preset in configuration.customPresets {
            for item in preset.items where seenIDs.insert(item.id).inserted {
                combinedItems.append(item)
            }
        }
        if configuration.includeBuiltInPresets {
            let builtInItems = catalog.allBuiltInItems(
                appDisplayName: configuration.appDisplayName,
                urlScheme: configuration.urlScheme
            )
            for item in builtInItems where seenIDs.insert(item.id).inserted {
                combinedItems.append(item)
            }
        }

        availableItems = combinedItems

        var orderedCategories = ["全部"]
        var seenCats = Set<String>(["全部"])
        for item in combinedItems where seenCats.insert(item.category).inserted {
            orderedCategories.append(item.category)
        }
        categories = orderedCategories
    }

    private func loadInitialSelection() {
        if let saved = storage.loadSelection() {
            selectedStyle = saved.style
            selectedImageShape = saved.imageShape
            sectionTitle = saved.sectionTitle
            selectedPresetID = saved.selectedPresetID
            if !saved.selectedItems.isEmpty {
                selectedItems = Array(saved.selectedItems.prefix(configuration.maxSelectedItems))
            } else {
                selectedItems = Array(availableItems.prefix(min(5, configuration.maxSelectedItems)))
            }
            hasUnsavedChanges = false
            return
        }

        if let defaultPreset = presets.first(where: { $0.style != .appOriginal }) ?? presets.first {
            selectedPresetID = defaultPreset.id
            selectedStyle = defaultPreset.style
            selectedImageShape = defaultPreset.imageShape
            sectionTitle = defaultPreset.sectionTitle
            selectedItems = Array(defaultPreset.items.prefix(configuration.maxSelectedItems))
        } else {
            selectedStyle = .sectioned
            selectedImageShape = .hdtv
            sectionTitle = configuration.defaultSectionTitle
            selectedItems = Array(availableItems.prefix(min(5, configuration.maxSelectedItems)))
        }
        hasUnsavedChanges = false
    }
}
