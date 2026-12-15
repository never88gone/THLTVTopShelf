import Foundation

/// Configuration passed by a host app when presenting the Top Shelf picker.
public final class THLTVTopShelfConfiguration {
    public let appGroupIdentifier: String?
    public let keychainAccessGroup: String?
    public let storageKey: String
    public let appDisplayName: String?
    public let urlScheme: String?
    public let pageTitle: String
    public let pageSubtitle: String
    public let defaultSectionTitle: String
    public let theme: THLTVTopShelfTheme
    public let originalTopShelfPreviewImageName: String?
    public let customItems: [THLTVTopShelfItem]
    public let customPresets: [THLTVTopShelfPreset]
    public let includeBuiltInPresets: Bool
    public let maxSelectedItems: Int
    public let onSelectionSaved: ((THLTVTopShelfSelection) -> Void)?

    public init(
        appGroupIdentifier: String? = nil,
        keychainAccessGroup: String? = nil,
        storageKey: String = "com.thl.tvtopshelf.selection",
        appDisplayName: String? = nil,
        urlScheme: String? = nil,
        pageTitle: String = "Top Shelf 展示设置",
        pageSubtitle: String = "自定义 Apple TV 主屏幕顶部栏的展示风格、比例与内容",
        defaultSectionTitle: String = "精选推荐",
        theme: THLTVTopShelfTheme = .darkDefault,
        originalTopShelfPreviewImageName: String? = nil,
        customItems: [THLTVTopShelfItem] = [],
        customPresets: [THLTVTopShelfPreset] = [],
        includeBuiltInPresets: Bool = true,
        maxSelectedItems: Int = 10,
        onSelectionSaved: ((THLTVTopShelfSelection) -> Void)? = nil
    ) {
        self.appGroupIdentifier = appGroupIdentifier
        self.keychainAccessGroup = keychainAccessGroup
        self.storageKey = storageKey
        self.appDisplayName = appDisplayName
        self.urlScheme = urlScheme
        self.pageTitle = pageTitle
        self.pageSubtitle = pageSubtitle
        self.defaultSectionTitle = defaultSectionTitle
        self.theme = theme
        self.originalTopShelfPreviewImageName = originalTopShelfPreviewImageName
        self.customItems = customItems
        self.customPresets = customPresets
        self.includeBuiltInPresets = includeBuiltInPresets
        self.maxSelectedItems = max(1, maxSelectedItems)
        self.onSelectionSaved = onSelectionSaved
    }
}
