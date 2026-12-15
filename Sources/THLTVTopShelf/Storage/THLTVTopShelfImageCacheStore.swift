import Foundation

/// Manages rendered PNG artwork files inside the App Group shared container (or local cache fallback).
public final class THLTVTopShelfImageCacheStore {
    private let appGroupIdentifier: String?
    private let fileManager: FileManager
    private let folderName = "THLTVTopShelfImages"

    public init(
        appGroupIdentifier: String? = nil,
        fileManager: FileManager = .default
    ) {
        self.appGroupIdentifier = appGroupIdentifier
        self.fileManager = fileManager
    }

    /// Directory where rendered Top Shelf images are persisted for Extension access.
    public func cacheDirectoryURL() -> URL? {
        let baseURL: URL?
        if let groupID = appGroupIdentifier, !groupID.isEmpty,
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

    /// Saves PNG data under a deterministic file name and returns that file name.
    @discardableResult
    public func savePNGData(_ data: Data, fileName: String) -> String? {
        guard let directory = cacheDirectoryURL() else { return nil }
        let fileURL = directory.appendingPathComponent(fileName)
        do {
            try data.write(to: fileURL, options: .atomic)
            return fileName
        } catch {
            return nil
        }
    }

    /// Resolves a persisted file name into a readable local file URL if it exists.
    public func fileURL(for fileName: String) -> URL? {
        guard let directory = cacheDirectoryURL() else { return nil }
        let candidate = directory.appendingPathComponent(fileName)
        return fileManager.fileExists(atPath: candidate.path) ? candidate : nil
    }

    /// Removes stale cached PNGs that are no longer referenced by the active selection.
    public func removeUnusedFiles(keeping activeFileNames: Set<String>) {
        guard let directory = cacheDirectoryURL(),
              let files = try? fileManager.contentsOfDirectory(atPath: directory.path) else {
            return
        }
        for file in files where !activeFileNames.contains(file) {
            let target = directory.appendingPathComponent(file)
            try? fileManager.removeItem(at: target)
        }
    }

    /// Builds a filesystem-safe deterministic PNG name for an item + layout combination.
    public func makeFileName(
        itemID: String,
        style: THLTVTopShelfStyle,
        imageShape: THLTVTopShelfImageShape
    ) -> String {
        let safeID = itemID.replacingOccurrences(of: "[^A-Za-z0-9_-]", with: "_", options: .regularExpression)
        return "\(safeID)_\(style.rawValue)_\(imageShape.rawValue).png"
    }
}
