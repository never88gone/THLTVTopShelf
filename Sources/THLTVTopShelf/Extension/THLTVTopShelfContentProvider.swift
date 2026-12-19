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
        if let accessGroup = keychainAccessGroup, !accessGroup.isEmpty {
            let key = "\(storageKey).ext_hits"
            THLTVTopShelfExtensionMediaServer.shared.onRequestHit = { summary in
                let kc = THLTVTopShelfKeychainStore(accessGroup: accessGroup)
                let old = kc.loadData(forKey: key).flatMap { String(data: $0, encoding: .utf8) } ?? ""
                let combined = (old.isEmpty ? summary : "\(old)\n\(summary)").suffix(1500)
                kc.saveData(Data(String(combined).utf8), forKey: key)
            }
        }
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
        var hasLoopbackVideo = false
        var diagLines: [String] = [
            "time=\(Date())",
            "shouldOriginal=\(shouldOriginal)",
            "mediaServerState=\(THLTVTopShelfExtensionMediaServer.shared.lastStateDescription)",
            "servedCount=\(THLTVTopShelfExtensionMediaServer.shared.servedRequestCount)",
            "lastServed=\(THLTVTopShelfExtensionMediaServer.shared.lastServedSummary)"
        ]
        if let carousel = content as? TVTopShelfCarouselContent {
            let itemsInfo = carousel.items.map { item in
                let v = item.previewVideoURL?.absoluteString ?? "nil"
                if v.contains("127.0.0.1") { hasLoopbackVideo = true }
                return "id=\(item.identifier) imgPrefix=\(String((item.imageURL(for: .screenScale1x)?.absoluteString ?? "nil").prefix(48))) video=\(v)"
            }
            diagLines.append("carousel(style=\(carousel.style.rawValue), count=\(carousel.items.count)) -> \(itemsInfo.joined(separator: " | "))")
        } else if let inset = content as? TVTopShelfInsetContent {
            let urls = inset.items.map { $0.imageURL(for: .screenScale2x)?.absoluteString ?? "nil" }
            diagLines.append("inset(count=\(inset.items.count)) urls=\(urls.joined(separator: ","))")
            Self.logger.notice("Built inset content items=\(inset.items.count, privacy: .public) urls=\(urls.joined(separator: ","), privacy: .public)")
        } else if let sectioned = content as? TVTopShelfSectionedContent {
            diagLines.append("sectioned(sections=\(sectioned.sections.count))")
            Self.logger.notice("Built sectioned content sections=\(sectioned.sections.count, privacy: .public)")
        } else if content == nil {
            diagLines.append("content=nil")
            Self.logger.notice("Built nil content (fallback to static Top Shelf)")
        }
        if let accessGroup = keychainAccessGroup, !accessGroup.isEmpty {
            let kc = THLTVTopShelfKeychainStore(accessGroup: accessGroup)
            kc.saveData(Data(diagLines.joined(separator: "\n").utf8), forKey: "\(storageKey).ext_diag")
        }
        completionHandler(content)
        if hasLoopbackVideo {
            keepExtensionAliveBrieflyForVideoFetch()
        }
    }

    private func keepExtensionAliveBrieflyForVideoFetch() {
        DispatchQueue.global(qos: .utility).async {
            ProcessInfo.processInfo.performExpiringActivity(withReason: "THLTVTopShelf loopback video playback") { expired in
                guard !expired else { return }
                Thread.sleep(forTimeInterval: 10.0)
            }
        }
    }

    /// Called when the user chooses "App 原版" in the picker.
    /// By default passes `nil` so tvOS renders the app's static `AppIcon.brandassets` Top Shelf image.
    /// Host apps with existing custom dynamic Top Shelf logic can override this method.
    open func loadOriginalTopShelfContent(completionHandler: @escaping (TVTopShelfContent?) -> Void) {
        completionHandler(nil)
    }
}
