import Foundation

/// Configuration passed by a host app when presenting the Top Shelf or App Icon picker.
public final class THLTVTopShelfConfiguration {
    public let appGroupIdentifier: String?
    public let keychainAccessGroup: String?
    public let storageKey: String
    public let appDisplayName: String?
    public let urlScheme: String?
    public let pageTitle: String
    public let pageSubtitle: String
    public let appIconPageTitle: String
    public let appIconPageSubtitle: String
    public let defaultSectionTitle: String
    public let defaultStyle: THLTVTopShelfStyle
    public let defaultImageShape: THLTVTopShelfImageShape
    public let initialTab: THLTVTopShelfTab?
    public let theme: THLTVTopShelfTheme
    public let originalTopShelfPreviewImageName: String?
    public let customItems: [THLTVTopShelfItem]
    public let customPresets: [THLTVTopShelfPreset]
    public let includeBuiltInPresets: Bool
    public let appIconOptions: [THLTVAppIconOption]
    public let maxSelectedItems: Int
    public let onSelectionSaved: ((THLTVTopShelfSelection) -> Void)?
    public let onAppIconChanged: ((THLTVAppIconOption) -> Void)?

    public init(
        appGroupIdentifier: String? = nil,
        keychainAccessGroup: String? = nil,
        storageKey: String = "com.thl.tvtopshelf.selection",
        appDisplayName: String? = nil,
        urlScheme: String? = nil,
        pageTitle: String = "自定义桌面 Top Shelf",
        pageSubtitle: String = "先选顶部展示风格，再点选下方卡片（可多选轮播），点选后自动保存生效",
        appIconPageTitle: String = "选择 App 图标",
        appIconPageSubtitle: String = "点击任意图标即可立即切换并保存桌面应用图标",
        defaultSectionTitle: String = "精选推荐",
        defaultStyle: THLTVTopShelfStyle = .carousel,
        defaultImageShape: THLTVTopShelfImageShape = .hdtv,
        initialTab: THLTVTopShelfTab? = nil,
        theme: THLTVTopShelfTheme = .darkDefault,
        originalTopShelfPreviewImageName: String? = nil,
        customItems: [THLTVTopShelfItem] = [],
        customPresets: [THLTVTopShelfPreset] = [],
        includeBuiltInPresets: Bool = true,
        appIconOptions: [THLTVAppIconOption] = [],
        maxSelectedItems: Int = 10,
        onSelectionSaved: ((THLTVTopShelfSelection) -> Void)? = nil,
        onAppIconChanged: ((THLTVAppIconOption) -> Void)? = nil
    ) {
        self.appGroupIdentifier = appGroupIdentifier
        self.keychainAccessGroup = keychainAccessGroup
        self.storageKey = storageKey
        self.appDisplayName = appDisplayName
        self.urlScheme = urlScheme
        self.pageTitle = pageTitle
        self.pageSubtitle = pageSubtitle
        self.appIconPageTitle = appIconPageTitle
        self.appIconPageSubtitle = appIconPageSubtitle
        self.defaultSectionTitle = defaultSectionTitle
        self.defaultStyle = defaultStyle
        self.defaultImageShape = defaultImageShape
        self.initialTab = initialTab
        self.theme = theme
        self.originalTopShelfPreviewImageName = originalTopShelfPreviewImageName
        self.customItems = customItems
        self.customPresets = customPresets
        self.includeBuiltInPresets = includeBuiltInPresets
        self.appIconOptions = appIconOptions
        self.maxSelectedItems = max(1, maxSelectedItems)
        self.onSelectionSaved = onSelectionSaved
        self.onAppIconChanged = onAppIconChanged
    }
}
