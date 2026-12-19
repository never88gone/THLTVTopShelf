import Foundation
import TVServices

/// Persists and loads Top Shelf configurations across the host app and Top Shelf Extension
/// via App Group and/or shared Keychain Access Group.
public final class THLTVTopShelfStorage {
    public let appGroupIdentifier: String?
    public let keychainAccessGroup: String?
    public let storageKey: String
    public let imageCacheStore: THLTVTopShelfImageCacheStore
    public let mediaStore: THLTVTopShelfMediaStore

    private let userDefaults: UserDefaults
    private let keychainStore: THLTVTopShelfKeychainStore?
    private let renderer: THLTVTopShelfArtworkRenderer
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(
        appGroupIdentifier: String? = nil,
        keychainAccessGroup: String? = nil,
        storageKey: String = "com.thl.tvtopshelf.selection",
        renderer: THLTVTopShelfArtworkRenderer = .shared
    ) {
        self.appGroupIdentifier = appGroupIdentifier
        self.keychainAccessGroup = keychainAccessGroup
        self.storageKey = storageKey
        self.renderer = renderer
        self.imageCacheStore = THLTVTopShelfImageCacheStore(appGroupIdentifier: appGroupIdentifier)
        self.mediaStore = THLTVTopShelfMediaStore(
            appGroupIdentifier: appGroupIdentifier,
            keychainAccessGroup: keychainAccessGroup,
            storageKey: storageKey
        )

        if let groupID = appGroupIdentifier,
           !groupID.isEmpty,
           let sharedDefaults = UserDefaults(suiteName: groupID) {
            self.userDefaults = sharedDefaults
        } else {
            self.userDefaults = .standard
        }

        if let accessGroup = keychainAccessGroup, !accessGroup.isEmpty {
            self.keychainStore = THLTVTopShelfKeychainStore(accessGroup: accessGroup)
        } else {
            self.keychainStore = nil
        }
    }

    /// Loads the saved Top Shelf selection if present.
    public func loadSelection() -> THLTVTopShelfSelection? {
        if let kcData = keychainStore?.loadData(forKey: storageKey),
           let decoded = try? decoder.decode(THLTVTopShelfSelection.self, from: kcData) {
            return decoded
        }
        guard let data = userDefaults.data(forKey: storageKey) else {
            return nil
        }
        return try? decoder.decode(THLTVTopShelfSelection.self, from: data)
    }

    /// Saves the selection, materializes built-in artwork into the shared cache, and notifies tvOS.
    @discardableResult
    public func saveSelection(
        _ selection: THLTVTopShelfSelection,
        theme: THLTVTopShelfTheme = .darkDefault,
        notifySystem: Bool = true
    ) -> THLTVTopShelfSelection {
        var prepared = selection
        prepared.updatedAt = Date()

        var retainedFiles = Set<String>()
        prepared.selectedItems = selection.selectedItems.map { item in
            var updatedItem = item
            let isUploadedLocal = updatedItem.id.hasPrefix("uploaded.")
                || (updatedItem.cachedImageFileName.flatMap { mediaStore.fileURL(for: $0) } != nil)
            let hasRemoteImage = !(updatedItem.imageURLString?.isEmpty ?? true)

            let isClockItem = (updatedItem.artworkStyle?.isClockTheme == true)
            if isClockItem {
                updatedItem.cachedImageFileName = nil
            } else if !isUploadedLocal && !hasRemoteImage {
                let fileName = imageCacheStore.makeFileName(
                    itemID: updatedItem.id,
                    style: selection.style,
                    imageShape: selection.imageShape
                )
                if let pngData = renderer.renderPNGData(
                    for: updatedItem,
                    style: selection.style,
                    imageShape: selection.imageShape,
                    theme: theme
                ), let savedName = imageCacheStore.savePNGData(pngData, fileName: fileName) {
                    updatedItem.cachedImageFileName = savedName
                    retainedFiles.insert(savedName)
                }
            }
            return updatedItem
        }

        prepared.selectedItemIDs = prepared.selectedItems.map(\.id)
        imageCacheStore.removeUnusedFiles(keeping: retainedFiles)

        if let data = try? encoder.encode(prepared) {
            userDefaults.set(data, forKey: storageKey)
            keychainStore?.saveData(data, forKey: storageKey)
        }

        if notifySystem {
            notifyTopShelfContentChanged()
        }

        return prepared
    }

    /// Clears the saved selection and cached artwork files.
    public func clearSelection(notifySystem: Bool = true) {
        userDefaults.removeObject(forKey: storageKey)
        keychainStore?.deleteData(forKey: storageKey)
        imageCacheStore.removeUnusedFiles(keeping: [])
        if notifySystem {
            notifyTopShelfContentChanged()
        }
    }

    /// Resolves the best display image URL for an item, rendering on demand when needed.
    public func resolvedImageURL(
        for item: THLTVTopShelfItem,
        style: THLTVTopShelfStyle,
        imageShape: THLTVTopShelfImageShape,
        theme: THLTVTopShelfTheme = .darkDefault,
        preferExtensionLoopback: Bool = false
    ) -> URL? {
        if let rawURL = item.imageURLString, !rawURL.isEmpty, let url = URL(string: rawURL) {
            return url
        }

        if item.artworkStyle?.isClockTheme == true {
            if preferExtensionLoopback && !mediaStore.hasAppGroupContainer,
               let jpgData = renderer.renderJPEGData(
                for: item,
                style: style,
                imageShape: imageShape,
                theme: theme
               ) {
                return URL(string: "data:image/jpeg;base64,\(jpgData.base64EncodedString())")
            }
            if let pngData = renderer.renderPNGData(
                for: item,
                style: style,
                imageShape: imageShape,
                theme: theme
            ) {
                let minuteStamp = Int(Date().timeIntervalSince1970 / 60.0)
                let fileName = "\(item.id)_\(style.rawValue)_\(minuteStamp).png"
                if let savedName = imageCacheStore.savePNGData(pngData, fileName: fileName) {
                    return imageCacheStore.fileURL(for: savedName)
                }
            }
        }

        if let cachedName = item.cachedImageFileName {
            if mediaStore.hasAppGroupContainer,
               let sharedURL = mediaStore.fileURL(for: cachedName) {
                return sharedURL
            }
            if preferExtensionLoopback,
               let data = mediaStore.loadMediaData(forFileName: cachedName) {
                let mime = cachedName.lowercased().hasSuffix(".png") ? "image/png" : "image/jpeg"
                if let dataURL = URL(string: "data:\(mime);base64,\(data.base64EncodedString())") {
                    return dataURL
                }
            }
            if !preferExtensionLoopback, let localURL = mediaStore.fileURL(for: cachedName) {
                return localURL
            }
        }

        if let bundledName = item.bundledImageName, !bundledName.isEmpty {
            let hasAppGroup = !(appGroupIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            if style == .carousel, bundledName.hasPrefix("ts_") {
                let fullName = "ts_full_" + bundledName.dropFirst(3)
                if let fullURL = THLTVTopShelfResourceBundle.shared.imageURL(named: fullName) {
                    return fullURL
                }
            }
            if !hasAppGroup || style == .carousel || style == .inset || style == .appOriginal || (style == .sectioned && imageShape == .hdtv) {
                if let bundleURL = THLTVTopShelfResourceBundle.shared.imageURL(named: bundledName) {
                    return bundleURL
                }
            }
        }

        if let cachedName = item.cachedImageFileName,
           let existingURL = imageCacheStore.fileURL(for: cachedName) {
            return existingURL
        }

        let fileName = imageCacheStore.makeFileName(
            itemID: item.id,
            style: style,
            imageShape: imageShape
        )
        if let existingURL = imageCacheStore.fileURL(for: fileName) {
            return existingURL
        }

        guard let pngData = renderer.renderPNGData(
            for: item,
            style: style,
            imageShape: imageShape,
            theme: theme
        ) else {
            return nil
        }

        if preferExtensionLoopback && !mediaStore.hasAppGroupContainer {
            return URL(string: "data:image/png;base64,\(pngData.base64EncodedString())")
        }

        guard let savedName = imageCacheStore.savePNGData(pngData, fileName: fileName) else {
            return nil
        }

        return imageCacheStore.fileURL(for: savedName)
    }

    /// Resolves the preview video URL for a video carousel item if present.
    public func resolvedVideoURL(
        for item: THLTVTopShelfItem,
        preferExtensionLoopback: Bool = false
    ) -> URL? {
        if let rawVideo = item.videoURLString?.trimmingCharacters(in: .whitespacesAndNewlines),
           !rawVideo.isEmpty,
           let url = URL(string: rawVideo) {
            return url
        }
        if let bundledVideo = item.bundledVideoName, !bundledVideo.isEmpty,
           let bundleURL = THLTVTopShelfResourceBundle.shared.videoURL(named: bundledVideo) {
            return bundleURL
        }
        if let cachedVideo = item.cachedVideoFileName {
            if mediaStore.hasAppGroupContainer,
               let fileURL = mediaStore.fileURL(for: cachedVideo) {
                return fileURL
            }
            if preferExtensionLoopback,
               let data = mediaStore.loadMediaData(forFileName: cachedVideo) {
                let lower = cachedVideo.lowercased()
                let mime = lower.hasSuffix(".mov") ? "video/quicktime" : "video/mp4"
                if let loopback = THLTVTopShelfExtensionMediaServer.shared.registerMedia(
                    data: data,
                    fileName: cachedVideo,
                    contentType: mime
                ) {
                    return loopback
                }
            }
            if !preferExtensionLoopback, let localURL = mediaStore.fileURL(for: cachedVideo) {
                return localURL
            }
        }
        return nil
    }

    /// Notifies tvOS that Top Shelf content has changed and should be reloaded.
    public func notifyTopShelfContentChanged() {
        TVTopShelfContentProvider.topShelfContentDidChange()
    }
}
