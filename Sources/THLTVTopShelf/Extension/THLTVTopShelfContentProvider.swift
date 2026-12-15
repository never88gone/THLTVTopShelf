import Foundation
import OSLog
import TVServices

/// Ready-to-subclass TVTopShelfContentProvider for host app Top Shelf Extensions.
/// Subclass this provider in your tvOS Top Shelf Extension target and override `appGroupIdentifier`.
open class THLTVTopShelfContentProvider: TVTopShelfContentProvider {
    /// Shared App Group identifier matching the host app's THLTVTopShelfConfiguration.
    open var appGroupIdentifier: String? {
        nil
    }

    /// Optional shared Keychain Access Group matching the host app's THLTVTopShelfConfiguration.
    open var keychainAccessGroup: String? {
        nil
    }

    /// Storage key matching the host app's THLTVTopShelfConfiguration.
    open var storageKey: String {
        "com.thl.tvtopshelf.selection"
    }

    /// Optional display name used when falling back to built-in default content.
    open var appDisplayName: String? {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
    }

    /// Optional URL scheme used for Top Shelf card deep links into the host app.
    open var urlScheme: String? {
        nil
    }

    /// Theme used when rendering built-in artwork inside the Extension.
    open var theme: THLTVTopShelfTheme {
        .darkDefault
    }

    private static let logger = Logger(subsystem: "com.thl.tvtopshelf", category: "ContentProvider")

    open override func loadTopShelfContent(completionHandler: @escaping (TVTopShelfContent?) -> Void) {
        let builder = THLTVTopShelfContentBuilder(
            appGroupIdentifier: appGroupIdentifier,
            keychainAccessGroup: keychainAccessGroup,
            storageKey: storageKey,
            appDisplayName: appDisplayName,
            urlScheme: urlScheme,
            theme: theme
        )
        let shouldOriginal = builder.shouldUseOriginalAppTopShelf()
        Self.logger.notice("loadTopShelfContent shouldUseOriginal=\(shouldOriginal, privacy: .public)")
        if shouldOriginal {
            loadOriginalTopShelfContent(completionHandler: completionHandler)
            return
        }
        let content = builder.buildCurrentContent()
        if let inset = content as? TVTopShelfInsetContent {
            let urls = inset.items.map { $0.imageURL(for: .screenScale2x)?.absoluteString ?? "nil" }
            Self.logger.notice("Built inset content items=\(inset.items.count, privacy: .public) urls=\(urls.joined(separator: ","), privacy: .public)")
        } else if let sectioned = content as? TVTopShelfSectionedContent {
            Self.logger.notice("Built sectioned content sections=\(sectioned.sections.count, privacy: .public)")
        } else if content == nil {
            Self.logger.notice("Built nil content (fallback to static Top Shelf)")
        }
        completionHandler(content)
    }

    /// Called when the user chooses "App 原版" in the picker.
    /// By default passes `nil` so tvOS renders the app's static `AppIcon.brandassets` Top Shelf image.
    /// Host apps with existing custom dynamic Top Shelf logic can override this method.
    open func loadOriginalTopShelfContent(completionHandler: @escaping (TVTopShelfContent?) -> Void) {
        completionHandler(nil)
    }
}
