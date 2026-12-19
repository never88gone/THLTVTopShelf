import Foundation
import TVServices

/// Builds TVTopShelfContent instances from saved THLTVTopShelfSelection data.
public final class THLTVTopShelfContentBuilder {
    private let storage: THLTVTopShelfStorage
    private let catalog: THLTVTopShelfBuiltInCatalog
    private let theme: THLTVTopShelfTheme
    private let appDisplayName: String?
    private let urlScheme: String?

    public init(
        appGroupIdentifier: String? = nil,
        keychainAccessGroup: String? = nil,
        storageKey: String = "com.thl.tvtopshelf.selection",
        appDisplayName: String? = nil,
        urlScheme: String? = nil,
        theme: THLTVTopShelfTheme = .darkDefault,
        catalog: THLTVTopShelfBuiltInCatalog = THLTVTopShelfBuiltInCatalog()
    ) {
        self.storage = THLTVTopShelfStorage(
            appGroupIdentifier: appGroupIdentifier,
            keychainAccessGroup: keychainAccessGroup,
            storageKey: storageKey
        )
        self.catalog = catalog
        self.theme = theme
        self.appDisplayName = appDisplayName
        self.urlScheme = urlScheme
    }

    /// Returns true when the saved (or default) selection specifies using the host app's original Top Shelf.
    public func shouldUseOriginalAppTopShelf() -> Bool {
        let selection = storage.loadSelection()
            ?? catalog.defaultSelection(appDisplayName: appDisplayName, urlScheme: urlScheme)
        return selection.style == .appOriginal
    }

    /// Loads saved selection (falling back to built-in default) and builds TVTopShelfContent.
    public func buildCurrentContent() -> TVTopShelfContent? {
        let selection = storage.loadSelection()
            ?? catalog.defaultSelection(appDisplayName: appDisplayName, urlScheme: urlScheme)
        return buildContent(from: selection)
    }

    /// Builds a TVTopShelfContent directly from a given selection model.
    /// Returns `nil` when `selection.style == .appOriginal` so tvOS displays the host app's static Top Shelf.
    public func buildContent(from selection: THLTVTopShelfSelection) -> TVTopShelfContent? {
        if selection.style == .appOriginal {
            return nil
        }

        let items = selection.selectedItems.isEmpty
            ? catalog.defaultSelection(appDisplayName: appDisplayName, urlScheme: urlScheme).selectedItems
            : selection.selectedItems

        guard !items.isEmpty else { return nil }

        switch selection.style {
        case .appOriginal:
            return nil
        case .sectioned:
            return buildSectionedContent(
                items: items,
                imageShape: selection.imageShape,
                sectionTitle: selection.sectionTitle,
                entryConfig: selection.entryConfig
            )
        case .inset:
            return buildInsetContent(
                items: items,
                entryConfig: selection.entryConfig
            )
        case .carousel:
            return buildCarouselContent(
                items: items,
                contextTitle: selection.sectionTitle,
                carouselMode: selection.carouselMode,
                entryConfig: selection.entryConfig
            )
        }
    }

    private func buildSectionedContent(
        items: [THLTVTopShelfItem],
        imageShape: THLTVTopShelfImageShape,
        sectionTitle: String,
        entryConfig: THLTVTopShelfEntryConfig
    ) -> TVTopShelfSectionedContent {
        let sectionedItems: [TVTopShelfSectionedItem] = items.map { item in
            let shelfItem = TVTopShelfSectionedItem(identifier: item.id)
            shelfItem.title = resolvedTitle(for: item, entryConfig: entryConfig)
            shelfItem.imageShape = imageShape.tvTopShelfImageShape

            if let imageURL = storage.resolvedImageURL(
                for: item,
                style: .sectioned,
                imageShape: imageShape,
                theme: theme,
                preferExtensionLoopback: true
            ) {
                shelfItem.setImageURL(imageURL, for: .screenScale1x)
                shelfItem.setImageURL(imageURL, for: .screenScale2x)
            }

            if let displayURL = resolveDisplayURL(for: item, entryConfig: entryConfig) {
                shelfItem.displayAction = TVTopShelfAction(url: displayURL)
            }
            if let playURL = resolvePlayURL(for: item, entryConfig: entryConfig) {
                shelfItem.playAction = TVTopShelfAction(url: playURL)
            }

            return shelfItem
        }

        let section = TVTopShelfItemCollection(items: sectionedItems)
        section.title = sectionTitle
        return TVTopShelfSectionedContent(sections: [section])
    }

    private func buildInsetContent(
        items: [THLTVTopShelfItem],
        entryConfig: THLTVTopShelfEntryConfig
    ) -> TVTopShelfInsetContent {
        let insetItems: [TVTopShelfItem] = items.map { item in
            let shelfItem = TVTopShelfItem(identifier: item.id)
            shelfItem.title = resolvedTitle(for: item, entryConfig: entryConfig)

            if let imageURL = storage.resolvedImageURL(
                for: item,
                style: .inset,
                imageShape: .hdtv,
                theme: theme,
                preferExtensionLoopback: true
            ) {
                shelfItem.setImageURL(imageURL, for: .screenScale1x)
                shelfItem.setImageURL(imageURL, for: .screenScale2x)
            }

            if entryConfig.enabled || !item.isBuiltIn {
                if let displayURL = resolveDisplayURL(for: item, entryConfig: entryConfig) {
                    shelfItem.displayAction = TVTopShelfAction(url: displayURL)
                }
                if let playURL = resolvePlayURL(for: item, entryConfig: entryConfig) {
                    shelfItem.playAction = TVTopShelfAction(url: playURL)
                }
            }

            return shelfItem
        }

        return TVTopShelfInsetContent(items: insetItems)
    }

    private func buildCarouselContent(
        items: [THLTVTopShelfItem],
        contextTitle: String,
        carouselMode: THLTVTopShelfCarouselMode,
        entryConfig: THLTVTopShelfEntryConfig
    ) -> TVTopShelfCarouselContent {
        let shouldShowEntries = carouselMode != .pure || entryConfig.enabled
        let carouselItems: [TVTopShelfCarouselItem] = items.map { item in
            let shelfItem = TVTopShelfCarouselItem(identifier: item.id)

            if let imageURL = storage.resolvedImageURL(
                for: item,
                style: .carousel,
                imageShape: .hdtv,
                theme: theme,
                preferExtensionLoopback: true
            ) {
                shelfItem.setImageURL(imageURL, for: .screenScale1x)
                shelfItem.setImageURL(imageURL, for: .screenScale2x)
            }

            if item.mediaKind == .video,
               let videoURL = storage.resolvedVideoURL(for: item, preferExtensionLoopback: true) {
                shelfItem.previewVideoURL = videoURL
            }

            if shouldShowEntries {
                shelfItem.title = resolvedTitle(for: item, entryConfig: entryConfig)
                shelfItem.summary = resolvedSubtitle(for: item, entryConfig: entryConfig)
                shelfItem.contextTitle = resolvedBadge(for: item, fallback: contextTitle, entryConfig: entryConfig)
                if let displayURL = resolveDisplayURL(for: item, entryConfig: entryConfig) {
                    shelfItem.displayAction = TVTopShelfAction(url: displayURL)
                }
                if let playURL = resolvePlayURL(for: item, entryConfig: entryConfig) {
                    shelfItem.playAction = TVTopShelfAction(url: playURL)
                }
            }

            return shelfItem
        }

        let tvStyle: TVTopShelfCarouselContent.Style = (carouselMode == .details) ? .details : .actions
        return TVTopShelfCarouselContent(style: tvStyle, items: carouselItems)
    }

    private func resolvedTitle(for item: THLTVTopShelfItem, entryConfig: THLTVTopShelfEntryConfig) -> String {
        let custom = entryConfig.customTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if entryConfig.enabled && !custom.isEmpty {
            return custom
        }
        return item.title
    }

    private func resolvedSubtitle(for item: THLTVTopShelfItem, entryConfig: THLTVTopShelfEntryConfig) -> String {
        let custom = entryConfig.customSubtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if entryConfig.enabled && !custom.isEmpty {
            return custom
        }
        return item.subtitle
    }

    private func resolvedBadge(
        for item: THLTVTopShelfItem,
        fallback: String,
        entryConfig: THLTVTopShelfEntryConfig
    ) -> String {
        let custom = entryConfig.customBadge.trimmingCharacters(in: .whitespacesAndNewlines)
        if entryConfig.enabled && !custom.isEmpty {
            return custom
        }
        return item.badge ?? fallback
    }

    private func resolveDisplayURL(for item: THLTVTopShelfItem, entryConfig: THLTVTopShelfEntryConfig) -> URL? {
        let customPath = entryConfig.deepLinkPath.trimmingCharacters(in: .whitespacesAndNewlines)
        let pathToUse = (entryConfig.enabled && !customPath.isEmpty) ? customPath : item.deepLinkPath
        return resolveActionURL(path: pathToUse, fallbackSegment: "item", itemID: item.id)
    }

    private func resolvePlayURL(for item: THLTVTopShelfItem, entryConfig: THLTVTopShelfEntryConfig) -> URL? {
        let customPath = entryConfig.playActionPath.trimmingCharacters(in: .whitespacesAndNewlines)
        let pathToUse = (entryConfig.enabled && !customPath.isEmpty) ? customPath : item.playActionPath
        return resolveActionURL(path: pathToUse, fallbackSegment: "play", itemID: item.id)
    }

    private func resolveActionURL(path: String?, fallbackSegment: String, itemID: String) -> URL? {
        if let path, let url = URL(string: path), url.scheme != nil {
            return url
        }
        guard let urlScheme, !urlScheme.isEmpty else {
            return nil
        }
        let trimmed = (path ?? "\(fallbackSegment)/\(itemID)").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return URL(string: "\(urlScheme)://\(trimmed)")
    }
}
