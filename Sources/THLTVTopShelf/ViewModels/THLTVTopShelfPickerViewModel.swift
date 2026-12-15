import Foundation

/// ViewModel for the simplified Top Shelf picker where clicking any card immediately saves and applies.
public final class THLTVTopShelfPickerViewModel {
    public let configuration: THLTVTopShelfConfiguration
    public let storage: THLTVTopShelfStorage
    public let catalog: THLTVTopShelfBuiltInCatalog

    public private(set) var availableItems: [THLTVTopShelfItem] = []
    public private(set) var selectedStyle: THLTVTopShelfStyle
    public private(set) var selectedImageShape: THLTVTopShelfImageShape
    public private(set) var selectedItemID: String?
    public private(set) var isUsingAppOriginal: Bool = false

    public var onStateChanged: (() -> Void)?
    public var onStatusMessage: ((String) -> Void)?

    public init(
        configuration: THLTVTopShelfConfiguration,
        catalog: THLTVTopShelfBuiltInCatalog = THLTVTopShelfBuiltInCatalog()
    ) {
        self.configuration = configuration
        self.catalog = catalog
        self.selectedStyle = (configuration.defaultStyle == .appOriginal) ? .carousel : configuration.defaultStyle
        self.selectedImageShape = configuration.defaultImageShape
        self.storage = THLTVTopShelfStorage(
            appGroupIdentifier: configuration.appGroupIdentifier,
            keychainAccessGroup: configuration.keychainAccessGroup,
            storageKey: configuration.storageKey
        )

        loadCatalogItems()
        loadInitialSelection()
    }

    /// Immediately selects and saves the host app's original Top Shelf mode.
    @discardableResult
    public func selectAppOriginalAndSave() -> THLTVTopShelfSelection {
        isUsingAppOriginal = true
        selectedItemID = nil

        let draft = THLTVTopShelfSelection(
            style: .appOriginal,
            imageShape: selectedImageShape,
            sectionTitle: configuration.defaultSectionTitle,
            selectedItemIDs: [],
            selectedItems: [],
            selectedPresetID: "preset.app_original",
            updatedAt: Date()
        )
        let saved = storage.saveSelection(draft, theme: configuration.theme, notifySystem: true)
        configuration.onSelectionSaved?(saved)
        onStateChanged?()
        onStatusMessage?("已切换并保存为「App 原版 Top Shelf」")
        return saved
    }

    /// Immediately selects a Top Shelf card, saves it, and refreshes tvOS Top Shelf.
    @discardableResult
    public func selectItemAndSave(_ item: THLTVTopShelfItem) -> THLTVTopShelfSelection {
        isUsingAppOriginal = false
        selectedItemID = item.id

        let targetStyle = (configuration.defaultStyle == .appOriginal) ? .carousel : configuration.defaultStyle
        selectedStyle = targetStyle

        let draft = THLTVTopShelfSelection(
            style: targetStyle,
            imageShape: selectedImageShape,
            sectionTitle: configuration.defaultSectionTitle,
            selectedItemIDs: [item.id],
            selectedItems: [item],
            selectedPresetID: nil,
            updatedAt: Date()
        )
        let saved = storage.saveSelection(draft, theme: configuration.theme, notifySystem: true)
        configuration.onSelectionSaved?(saved)
        onStateChanged?()
        onStatusMessage?("已保存「\(item.title)」为当前 Top Shelf")
        return saved
    }

    // MARK: - Compatibility helpers for existing tests and callers

    public var selectedItems: [THLTVTopShelfItem] {
        guard !isUsingAppOriginal, let id = selectedItemID,
              let item = availableItems.first(where: { $0.id == id }) else {
            return []
        }
        return [item]
    }

    public func isItemSelected(_ itemID: String) -> Bool {
        !isUsingAppOriginal && selectedItemID == itemID
    }

    private func loadCatalogItems() {
        var seenIDs = Set<String>()
        var combined: [THLTVTopShelfItem] = []

        for item in configuration.customItems where seenIDs.insert(item.id).inserted {
            combined.append(item)
        }
        for preset in configuration.customPresets {
            for item in preset.items where seenIDs.insert(item.id).inserted {
                combined.append(item)
            }
        }
        if configuration.includeBuiltInPresets {
            let hasAppGroup = !(configuration.appGroupIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            let builtIn = catalog.allBuiltInItems(
                appDisplayName: configuration.appDisplayName,
                urlScheme: configuration.urlScheme
            )
            for item in builtIn where seenIDs.insert(item.id).inserted {
                let hasDirectMedia = !(item.bundledImageName?.isEmpty ?? true) || !(item.imageURLString?.isEmpty ?? true)
                if hasAppGroup || hasDirectMedia {
                    combined.append(item)
                }
            }
        }
        availableItems = combined
    }

    private func loadInitialSelection() {
        if let saved = storage.loadSelection() {
            if saved.style == .appOriginal {
                isUsingAppOriginal = true
                selectedItemID = nil
            } else {
                isUsingAppOriginal = false
                selectedStyle = saved.style
                selectedImageShape = saved.imageShape
                selectedItemID = saved.selectedItems.first?.id ?? availableItems.first?.id
            }
            return
        }

        isUsingAppOriginal = false
        selectedItemID = availableItems.first?.id
    }
}
