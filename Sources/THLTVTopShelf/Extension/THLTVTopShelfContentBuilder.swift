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
                sectionTitle: selection.sectionTitle
            )
        case .inset:
            return buildInsetContent(items: items)
        case .carousel:
            return buildCarouselContent(items: items, contextTitle: selection.sectionTitle)
        }
    }

    private func buildSectionedContent(
        items: [THLTVTopShelfItem],
        imageShape: THLTVTopShelfImageShape,
        sectionTitle: String
    ) -> TVTopShelfSectionedContent {
        let sectionedItems: [TVTopShelfSectionedItem] = items.map { item in
            let shelfItem = TVTopShelfSectionedItem(identifier: item.id)
            shelfItem.title = item.title
            shelfItem.imageShape = imageShape.tvTopShelfImageShape

            if let imageURL = storage.resolvedImageURL(
                for: item,
                style: .sectioned,
                imageShape: imageShape,
                theme: theme
            ) {
                shelfItem.setImageURL(imageURL, for: .screenScale1x)
                shelfItem.setImageURL(imageURL, for: .screenScale2x)
            }

            if let displayURL = resolveActionURL(path: item.deepLinkPath, fallbackSegment: "item", itemID: item.id) {
                shelfItem.displayAction = TVTopShelfAction(url: displayURL)
            }
            if let playURL = resolveActionURL(path: item.playActionPath, fallbackSegment: "play", itemID: item.id) {
                shelfItem.playAction = TVTopShelfAction(url: playURL)
            }

            return shelfItem
        }

        let section = TVTopShelfItemCollection(items: sectionedItems)
        section.title = sectionTitle
        return TVTopShelfSectionedContent(sections: [section])
    }

    private func buildInsetContent(items: [THLTVTopShelfItem]) -> TVTopShelfInsetContent {
        let insetItems: [TVTopShelfItem] = items.map { item in
            let shelfItem = TVTopShelfItem(identifier: item.id)
            shelfItem.title = item.title

            if let imageURL = storage.resolvedImageURL(
                for: item,
                style: .inset,
                imageShape: .hdtv,
                theme: theme
            ) {
                shelfItem.setImageURL(imageURL, for: .screenScale1x)
                shelfItem.setImageURL(imageURL, for: .screenScale2x)
            }

            if let displayURL = resolveActionURL(path: item.deepLinkPath, fallbackSegment: "item", itemID: item.id) {
                shelfItem.displayAction = TVTopShelfAction(url: displayURL)
            }
            if let playURL = resolveActionURL(path: item.playActionPath, fallbackSegment: "play", itemID: item.id) {
                shelfItem.playAction = TVTopShelfAction(url: playURL)
            }

            return shelfItem
        }

        return TVTopShelfInsetContent(items: insetItems)
    }

    private func buildCarouselContent(
        items: [THLTVTopShelfItem],
        contextTitle: String
    ) -> TVTopShelfCarouselContent {
        let carouselItems: [TVTopShelfCarouselItem] = items.map { item in
            let shelfItem = TVTopShelfCarouselItem(identifier: item.id)

            if let imageURL = storage.resolvedImageURL(
                for: item,
                style: .carousel,
                imageShape: .hdtv,
                theme: theme
            ) {
                shelfItem.setImageURL(imageURL, for: .screenScale1x)
                shelfItem.setImageURL(imageURL, for: .screenScale2x)
            }

            // Built-in pure artwork banners should mirror the clean system default Top Shelf
            // without injecting extra "Play / More Info" action buttons or text overlays.
            if !item.isBuiltIn {
                shelfItem.title = item.title
                shelfItem.summary = item.subtitle
                shelfItem.contextTitle = item.badge ?? contextTitle
                if let displayURL = resolveActionURL(path: item.deepLinkPath, fallbackSegment: "item", itemID: item.id) {
                    shelfItem.displayAction = TVTopShelfAction(url: displayURL)
                }
                if let playURL = resolveActionURL(path: item.playActionPath, fallbackSegment: "play", itemID: item.id) {
                    shelfItem.playAction = TVTopShelfAction(url: playURL)
                }
            }

            return shelfItem
        }

        return TVTopShelfCarouselContent(style: .actions, items: carouselItems)
    }

    private func resolveActionURL(
        path: String?,
        fallbackSegment: String,
        itemID: String
    ) -> URL? {
        if let raw = path?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
            if let directURL = URL(string: raw), directURL.scheme != nil {
                return directURL
            }
            if let scheme = urlScheme?.trimmingCharacters(in: .whitespacesAndNewlines), !scheme.isEmpty {
                let trimmedPath = raw.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                return URL(string: "\(scheme)://\(trimmedPath)")
            }
        }

        guard let scheme = urlScheme?.trimmingCharacters(in: .whitespacesAndNewlines),
              !scheme.isEmpty else {
            return nil
        }
        return URL(string: "\(scheme)://topshelf/\(fallbackSegment)/\(itemID)")
    }
}
