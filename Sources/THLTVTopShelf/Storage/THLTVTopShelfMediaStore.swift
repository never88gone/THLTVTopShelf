import AVFoundation
import Foundation
import UIKit

/// Stores user-uploaded images, videos, and remote media entries for Top Shelf selection and playback.
/// Supports both App Group shared files and Keychain binary blobs (for zero-profile host apps).
public final class THLTVTopShelfMediaStore {
    public static let maxKeychainVideoBytes = 8 * 1024 * 1024

    public let appGroupIdentifier: String?
    public let storageKey: String

    private let fileManager: FileManager
    private let userDefaults: UserDefaults
    private let keychainStore: THLTVTopShelfKeychainStore?
    private let folderName = "THLTVTopShelfUploadedMedia"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private var metadataKey: String {
        "\(storageKey).uploaded_media"
    }

    public init(
        appGroupIdentifier: String? = nil,
        keychainAccessGroup: String? = nil,
        storageKey: String = "com.thl.tvtopshelf.selection",
        fileManager: FileManager = .default
    ) {
        self.appGroupIdentifier = appGroupIdentifier
        self.storageKey = storageKey
        self.fileManager = fileManager

        if let groupID = appGroupIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines),
           !groupID.isEmpty,
           let sharedDefaults = UserDefaults(suiteName: groupID) {
            self.userDefaults = sharedDefaults
        } else {
            self.userDefaults = .standard
        }

        if let accessGroup = keychainAccessGroup?.trimmingCharacters(in: .whitespacesAndNewlines),
           !accessGroup.isEmpty {
            self.keychainStore = THLTVTopShelfKeychainStore(accessGroup: accessGroup)
        } else {
            self.keychainStore = nil
        }
    }

    /// Indicates whether a shared App Group container is accessible for local files.
    public var hasAppGroupContainer: Bool {
        guard let groupID = appGroupIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines),
              !groupID.isEmpty else {
            return false
        }
        return fileManager.containerURL(forSecurityApplicationGroupIdentifier: groupID) != nil
    }

    /// Indicates whether Keychain Sharing is configured to bridge uploaded media without App Group.
    public var hasKeychainSharing: Bool {
        keychainStore != nil
    }

    /// Returns the shared or local directory where uploaded media files reside.
    public func mediaDirectoryURL() -> URL? {
        let baseURL: URL?
        if let groupID = appGroupIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines),
           !groupID.isEmpty,
           let containerURL = fileManager.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            baseURL = containerURL
                .appendingPathComponent("Library", isDirectory: true)
                .appendingPathComponent("Caches", isDirectory: true)
        } else {
            baseURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first
        }

        guard let resolvedBase = baseURL else { return nil }
        let directory = resolvedBase.appendingPathComponent(folderName, isDirectory: true)
        if !fileManager.fileExists(atPath: directory.path) {
            try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        return directory
    }

    /// Loads all uploaded/custom Top Shelf media items in newest-first order.
    public func loadUploadedItems() -> [THLTVTopShelfItem] {
        if let kcData = keychainStore?.loadData(forKey: metadataKey),
           let decoded = try? decoder.decode([THLTVTopShelfItem].self, from: kcData) {
            return decoded
        }
        guard let data = userDefaults.data(forKey: metadataKey),
              let decoded = try? decoder.decode([THLTVTopShelfItem].self, from: data) else {
            return []
        }
        return decoded
    }

    /// Resolves a stored uploaded file name into a readable local file URL, restoring from Keychain if needed.
    public func fileURL(for fileName: String) -> URL? {
        guard !fileName.isEmpty, let directory = mediaDirectoryURL() else { return nil }
        let candidate = directory.appendingPathComponent(fileName)
        if fileManager.fileExists(atPath: candidate.path) {
            return candidate
        }
        if let kcData = keychainStore?.loadData(forKey: mediaBlobKey(for: fileName)) {
            try? kcData.write(to: candidate, options: .atomic)
            if fileManager.fileExists(atPath: candidate.path) {
                return candidate
            }
        }
        return nil
    }

    /// Loads raw uploaded media bytes from local directory or Keychain binary store.
    public func loadMediaData(forFileName fileName: String) -> Data? {
        if let url = fileURL(for: fileName), let diskData = try? Data(contentsOf: url) {
            return diskData
        }
        return keychainStore?.loadData(forKey: mediaBlobKey(for: fileName))
    }

    /// Saves an uploaded image binary into the shared media folder and Keychain bridge if configured.
    @discardableResult
    public func saveUploadedImage(
        data: Data,
        title: String,
        originalFileName: String? = nil,
        deepLinkPath: String? = nil
    ) -> THLTVTopShelfItem? {
        guard !data.isEmpty,
              let image = UIImage(data: data),
              let directory = mediaDirectoryURL() else {
            return nil
        }

        let normalizedData = compressBannerImage(image) ?? data
        let itemID = makeUploadedID(prefix: "uploaded.img")
        let savedName = "\(safeFileSlug(itemID)).jpg"
        let targetURL = directory.appendingPathComponent(savedName)

        do {
            try normalizedData.write(to: targetURL, options: .atomic)
        } catch {
            return nil
        }

        if !hasAppGroupContainer {
            keychainStore?.saveData(normalizedData, forKey: mediaBlobKey(for: savedName))
        }

        let resolvedTitle = resolvedDisplayTitle(title, fallbackFileName: originalFileName, defaultTitle: "本地上传图片")
        let subtitle: String
        if hasAppGroupContainer {
            subtitle = "局域网上传图片 · App Group 共享"
        } else if hasKeychainSharing {
            subtitle = "局域网上传图片 · Keychain 同步扩展"
        } else {
            subtitle = "本地上传图片"
        }

        let item = THLTVTopShelfItem(
            id: itemID,
            title: resolvedTitle,
            subtitle: subtitle,
            badge: "图片",
            category: "我的上传",
            mediaKind: .image,
            cachedImageFileName: savedName,
            artworkStyle: .auroraCinema,
            symbolName: "photo.fill",
            deepLinkPath: deepLinkPath ?? "uploaded/image/\(itemID)",
            isBuiltIn: false
        )
        prependAndPersist(item)
        return item
    }

    /// Saves an uploaded video binary, generates a poster thumbnail, and syncs via App Group or Keychain.
    @discardableResult
    public func saveUploadedVideo(
        from tempFileURL: URL,
        title: String,
        originalFileName: String? = nil,
        theme: THLTVTopShelfTheme = .darkDefault,
        deepLinkPath: String? = nil
    ) -> THLTVTopShelfItem? {
        guard fileManager.fileExists(atPath: tempFileURL.path),
              let directory = mediaDirectoryURL() else {
            return nil
        }

        let videoData = try? Data(contentsOf: tempFileURL, options: .mappedIfSafe)
        if !hasAppGroupContainer, let videoData, videoData.count > Self.maxKeychainVideoBytes {
            return nil
        }

        let itemID = makeUploadedID(prefix: "uploaded.vid")
        let ext = sanitizedVideoExtension(from: originalFileName ?? tempFileURL.lastPathComponent)
        let savedVideoName = "\(safeFileSlug(itemID)).\(ext)"
        let targetVideoURL = directory.appendingPathComponent(savedVideoName)

        do {
            if fileManager.fileExists(atPath: targetVideoURL.path) {
                try fileManager.removeItem(at: targetVideoURL)
            }
            try fileManager.copyItem(at: tempFileURL, to: targetVideoURL)
        } catch {
            return nil
        }

        if !hasAppGroupContainer, let videoData {
            keychainStore?.saveData(videoData, forKey: mediaBlobKey(for: savedVideoName))
        }

        let posterName = "\(safeFileSlug(itemID))_poster.jpg"
        let posterURL = directory.appendingPathComponent(posterName)
        var generatedPosterName: String?
        if let posterData = extractOrFallbackPosterData(
            videoURL: targetVideoURL,
            title: title,
            theme: theme
        ) {
            try? posterData.write(to: posterURL, options: .atomic)
            if !hasAppGroupContainer {
                keychainStore?.saveData(posterData, forKey: mediaBlobKey(for: posterName))
            }
            generatedPosterName = posterName
        }

        let resolvedTitle = resolvedDisplayTitle(title, fallbackFileName: originalFileName, defaultTitle: "本地上传视频")
        let subtitle = hasAppGroupContainer
            ? "局域网上传视频 · App Group 轮播"
            : "局域网上传视频 · 支持全屏轮播播放"

        let item = THLTVTopShelfItem(
            id: itemID,
            title: resolvedTitle,
            subtitle: subtitle,
            badge: "视频轮播",
            category: "我的上传",
            mediaKind: .video,
            cachedImageFileName: generatedPosterName,
            cachedVideoFileName: savedVideoName,
            artworkStyle: .cyberNeon,
            symbolName: "video.fill",
            deepLinkPath: deepLinkPath ?? "uploaded/video/\(itemID)",
            playActionPath: "play/\(itemID)",
            isBuiltIn: false
        )
        prependAndPersist(item)
        return item
    }

    /// Registers a remote HTTP(S) image or video URL as a custom Top Shelf item.
    @discardableResult
    public func addRemoteMedia(
        kind: THLTVTopShelfMediaKind,
        mediaURLString: String,
        posterURLString: String? = nil,
        title: String
    ) -> THLTVTopShelfItem? {
        let trimmedMedia = mediaURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parsedMedia = URL(string: trimmedMedia),
              let scheme = parsedMedia.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            return nil
        }

        let itemID = makeUploadedID(prefix: kind == .video ? "uploaded.rvid" : "uploaded.rimg")
        let fallbackName = parsedMedia.lastPathComponent.isEmpty ? nil : parsedMedia.lastPathComponent
        let cleanTitle = resolvedDisplayTitle(
            title,
            fallbackFileName: fallbackName,
            defaultTitle: kind == .video ? "网络视频轮播" : "网络图片横幅"
        )

        let cleanPoster = posterURLString?.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedImageURL: String?
        if kind == .image {
            resolvedImageURL = trimmedMedia
        } else if let cleanPoster, !cleanPoster.isEmpty {
            resolvedImageURL = cleanPoster
        } else {
            resolvedImageURL = nil
        }

        let item = THLTVTopShelfItem(
            id: itemID,
            title: cleanTitle,
            subtitle: kind == .video ? "网络视频 · \(trimmedMedia)" : "网络图片 · \(trimmedMedia)",
            badge: kind == .video ? "视频轮播" : "网络图片",
            category: "我的上传",
            mediaKind: kind,
            imageURLString: resolvedImageURL,
            videoURLString: kind == .video ? trimmedMedia : nil,
            bundledImageName: (kind == .video && resolvedImageURL == nil) ? "ts_full_thlglass.jpg" : nil,
            artworkStyle: kind == .video ? .cyberNeon : .auroraCinema,
            symbolName: kind == .video ? "play.rectangle.fill" : "link",
            deepLinkPath: "remote/\(itemID)",
            playActionPath: kind == .video ? "play/\(itemID)" : nil,
            isBuiltIn: false
        )
        prependAndPersist(item)
        return item
    }

    /// Deletes an uploaded item and removes any associated local or Keychain media data.
    public func deleteUploadedItem(id: String) {
        var items = loadUploadedItems()
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        let removed = items.remove(at: index)
        persist(items)

        if let imgName = removed.cachedImageFileName {
            keychainStore?.deleteData(forKey: mediaBlobKey(for: imgName))
            if let directory = mediaDirectoryURL() {
                try? fileManager.removeItem(at: directory.appendingPathComponent(imgName))
            }
        }
        if let vidName = removed.cachedVideoFileName {
            keychainStore?.deleteData(forKey: mediaBlobKey(for: vidName))
            if let directory = mediaDirectoryURL() {
                try? fileManager.removeItem(at: directory.appendingPathComponent(vidName))
            }
        }
    }

    private func mediaBlobKey(for fileName: String) -> String {
        "\(storageKey).blob.\(fileName)"
    }

    private func prependAndPersist(_ item: THLTVTopShelfItem) {
        var current = loadUploadedItems()
        current.removeAll { $0.id == item.id }
        current.insert(item, at: 0)
        persist(current)
    }

    private func persist(_ items: [THLTVTopShelfItem]) {
        guard let data = try? encoder.encode(items) else { return }
        userDefaults.set(data, forKey: metadataKey)
        keychainStore?.saveData(data, forKey: metadataKey)
    }

    private func makeUploadedID(prefix: String) -> String {
        let shortUUID = UUID().uuidString.prefix(8).lowercased()
        let stamp = Int(Date().timeIntervalSince1970)
        return "\(prefix).\(stamp).\(shortUUID)"
    }

    private func safeFileSlug(_ raw: String) -> String {
        raw.replacingOccurrences(of: "[^A-Za-z0-9_-]", with: "_", options: .regularExpression)
    }

    private func resolvedDisplayTitle(_ raw: String, fallbackFileName: String?, defaultTitle: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        if let fallbackFileName, !fallbackFileName.isEmpty {
            let base = (fallbackFileName as NSString).deletingPathExtension
            if !base.isEmpty { return base }
        }
        return defaultTitle
    }

    private func sanitizedVideoExtension(from fileName: String?) -> String {
        let ext = (fileName as NSString?)?.pathExtension.lowercased() ?? ""
        switch ext {
        case "mov":
            return "mov"
        case "m4v":
            return "m4v"
        default:
            return "mp4"
        }
    }

    private func compressBannerImage(_ image: UIImage) -> Data? {
        let maxWidth: CGFloat = 1920
        let maxHeight: CGFloat = 1080
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }

        let scale = min(1.0, min(maxWidth / size.width, maxHeight / size.height))
        let targetSize = CGSize(width: round(size.width * scale), height: round(size.height * scale))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        let rendered = UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return rendered.jpegData(compressionQuality: 0.80)
    }

    private func extractOrFallbackPosterData(
        videoURL: URL,
        title: String,
        theme: THLTVTopShelfTheme
    ) -> Data? {
        let asset = AVURLAsset(url: videoURL)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 1920, height: 1080)
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero

        let durationSeconds = CMTimeGetSeconds(asset.duration)
        let candidateSeconds: [Double]
        if durationSeconds.isFinite && durationSeconds > 0.5 {
            candidateSeconds = [
                min(durationSeconds * 0.35, 2.0),
                min(durationSeconds * 0.65, 5.0),
                min(durationSeconds * 0.15, 0.8)
            ]
        } else {
            candidateSeconds = [0.2, 0.0]
        }

        for sec in candidateSeconds {
            let captureTime = CMTime(seconds: sec, preferredTimescale: 600)
            if let cgImage = try? generator.copyCGImage(at: captureTime, actualTime: nil),
               !isNearlyBlackCGImage(cgImage),
               let compressed = compressBannerImage(UIImage(cgImage: cgImage)) {
                return compressed
            }
        }

        // Fall back to exact tolerance-relaxed capture only if non-black frame exists
        generator.requestedTimeToleranceBefore = CMTime(seconds: 2.0, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: 2.0, preferredTimescale: 600)
        let midSec = (durationSeconds.isFinite && durationSeconds > 0.5) ? min(durationSeconds * 0.5, 3.0) : 0.2
        if let cgImage = try? generator.copyCGImage(at: CMTime(seconds: midSec, preferredTimescale: 600), actualTime: nil),
           !isNearlyBlackCGImage(cgImage),
           let compressed = compressBannerImage(UIImage(cgImage: cgImage)) {
            return compressed
        }

        let fallback = THLTVTopShelfItem(
            id: "poster.fallback",
            title: title.isEmpty ? "视频轮播" : title,
            subtitle: "Top Shelf Video",
            artworkStyle: .cyberNeon,
            symbolName: "play.rectangle.fill"
        )
        if let pngData = THLTVTopShelfArtworkRenderer.shared.renderPNGData(
            for: fallback,
            style: .carousel,
            imageShape: .hdtv,
            theme: theme
        ), let uiImage = UIImage(data: pngData) {
            return compressBannerImage(uiImage) ?? pngData
        }
        return nil
    }

    private func isNearlyBlackCGImage(_ cgImage: CGImage) -> Bool {
        guard cgImage.width > 0, cgImage.height > 0 else { return true }
        let sampleSize = 16
        var pixels = [UInt8](repeating: 0, count: sampleSize * sampleSize * 4)
        guard let ctx = CGContext(
            data: &pixels,
            width: sampleSize,
            height: sampleSize,
            bitsPerComponent: 8,
            bytesPerRow: sampleSize * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return false
        }
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: sampleSize, height: sampleSize))
        var maxLuminance: Int = 0
        for idx in stride(from: 0, to: pixels.count, by: 4) {
            let luma = (Int(pixels[idx]) + Int(pixels[idx + 1]) + Int(pixels[idx + 2])) / 3
            if luma > maxLuminance {
                maxLuminance = luma
            }
        }
        return maxLuminance < 16
    }
}
