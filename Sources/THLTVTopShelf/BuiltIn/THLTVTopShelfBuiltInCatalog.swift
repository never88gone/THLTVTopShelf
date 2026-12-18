import Foundation

/// Provides built-in Top Shelf presets and curated items combining real bundled Product
/// artworks and procedural artwork styles so any tvOS app works out of the box.
public final class THLTVTopShelfBuiltInCatalog {
    private let productCatalog: THLTVTopShelfProductAssetsCatalog

    public init(productCatalog: THLTVTopShelfProductAssetsCatalog = THLTVTopShelfProductAssetsCatalog()) {
        self.productCatalog = productCatalog
    }

    /// Returns all built-in ready-to-use Top Shelf presets customized for an optional host app name.
    public func presets(
        appDisplayName: String? = nil,
        urlScheme: String? = nil
    ) -> [THLTVTopShelfPreset] {
        let brandPrefix = normalizedBrandPrefix(appDisplayName)
        let productItems = productCatalog.items(urlScheme: urlScheme)

        let mediaItems = productItems.filter {
            ["product.thlglass", "product.thlemerald", "product.thltvcat", "product.thlredguo", "product.thldytv", "product.thltttv", "product.thlblbl", "product.thlreel"].contains($0.id)
        }
        let musicItems = productItems.filter {
            ["product.thlmusic_qs", "product.thlmusic_qq", "product.thlmusic_wy", "product.thldance"].contains($0.id)
        }
        let toolItems = productItems.filter {
            ["product.hsbbrowser_appstore", "product.hsbbrowser_pro", "product.hsbiptv", "product.hsbsmb", "product.thlhosts", "product.thlairplay"].contains($0.id)
        }
        let insetItems = Array(productItems.prefix(5))
        let carouselItems = productItems.filter {
            ["product.thlglass", "product.thlemerald", "product.thltvcat", "product.thlmusic_wy", "product.thlredguo"].contains($0.id)
        }

        return [
            THLTVTopShelfPreset(
                id: "preset.app_original",
                name: "使用 App 原版",
                subtitle: "保留并使用宿主 App 自带的原生 Top Shelf 展示效果",
                badge: "原版",
                style: .appOriginal,
                imageShape: .hdtv,
                sectionTitle: "\(brandPrefix)原版 Top Shelf",
                symbolName: "app.badge.checkmark.fill",
                artworkStyle: .minimalGeo,
                items: []
            ),
            THLTVTopShelfPreset(
                id: "preset.thl_inset_banner",
                name: "糖葫芦精选横幅",
                subtitle: "Inset 大画幅宽屏展示 · 完美还原 2320×720 原生横幅质感",
                badge: "主推",
                style: .inset,
                imageShape: .hdtv,
                sectionTitle: "\(brandPrefix)糖葫芦精选",
                symbolName: "rectangle.inset.filled",
                artworkStyle: .auroraCinema,
                items: insetItems
            ),
            THLTVTopShelfPreset(
                id: "preset.thl_media_sectioned",
                name: "糖葫芦影音卡片",
                subtitle: "16:9 宽屏卡片分组 · 收录影猫、红果、短视频、律动等",
                badge: "影音",
                style: .sectioned,
                imageShape: .hdtv,
                sectionTitle: "\(brandPrefix)糖葫芦影音精选",
                symbolName: "sparkles.tv.fill",
                artworkStyle: .crimsonSpotlight,
                items: mediaItems
            ),
            THLTVTopShelfPreset(
                id: "preset.thl_carousel",
                name: "糖葫芦全屏轮播",
                subtitle: "Carousel 沉浸式全屏焦点轮播 · 附带标题摘要与直达操作",
                badge: "沉浸",
                style: .carousel,
                imageShape: .hdtv,
                sectionTitle: "\(brandPrefix)糖葫芦视界",
                symbolName: "play.rectangle.on.rectangle.fill",
                artworkStyle: .cyberNeon,
                items: carouselItems
            ),
            THLTVTopShelfPreset(
                id: "preset.thl_music_poster",
                name: "音乐与氛围画廊",
                subtitle: "2:3 海报风格陈列 · 汽水、绿钻、黑胶等音乐视觉主题",
                badge: "音乐",
                style: .sectioned,
                imageShape: .poster,
                sectionTitle: "\(brandPrefix)音乐厅精选",
                symbolName: "music.note.list",
                artworkStyle: .emeraldForest,
                items: musicItems
            ),
            THLTVTopShelfPreset(
                id: "preset.thl_tools_square",
                name: "浏览器与投屏入口",
                subtitle: "1:1 方形快捷卡片 · 浏览器、IPTV、SMB、Hosts 与享屏",
                badge: "实用",
                style: .sectioned,
                imageShape: .square,
                sectionTitle: "\(brandPrefix)快捷工具",
                symbolName: "square.grid.2x2.fill",
                artworkStyle: .oceanHorizon,
                items: toolItems
            )
        ]
    }

    /// Returns all built-in Top Shelf items (19 bundled Product artworks + procedural themes).
    public func allBuiltInItems(
        appDisplayName: String? = nil,
        urlScheme: String? = nil
    ) -> [THLTVTopShelfItem] {
        var combined = productCatalog.items(urlScheme: urlScheme)
        let brandPrefix = normalizedBrandPrefix(appDisplayName)

        let proceduralExtras = [
            makeProceduralItem(
                id: "builtin.aurora",
                title: "\(brandPrefix)极光视界",
                subtitle: "内置矢量渐变主题 · 适配任意比例自适应排版",
                badge: "矢量",
                category: "艺术主题",
                artworkStyle: .auroraCinema,
                symbolName: "sparkles.tv.fill",
                urlScheme: urlScheme
            ),
            makeProceduralItem(
                id: "builtin.midnight",
                title: "深夜影院",
                subtitle: "静谧低光氛围 · 舒适客厅观影体验",
                badge: "矢量",
                category: "艺术主题",
                artworkStyle: .midnightStar,
                symbolName: "moon.stars.fill",
                urlScheme: urlScheme
            ),
            makeProceduralItem(
                id: "builtin.golden",
                title: "典藏金幕",
                subtitle: "黑金殿堂质感 · 呈现重磅经典内容",
                badge: "矢量",
                category: "艺术主题",
                artworkStyle: .goldenStage,
                symbolName: "crown.fill",
                urlScheme: urlScheme
            ),
            makeProceduralItem(
                id: "builtin.minimal",
                title: "极简几何空间",
                subtitle: "克制留白与高级灰阶 · 百搭各类主屏",
                badge: "矢量",
                category: "艺术主题",
                artworkStyle: .minimalGeo,
                symbolName: "cube.transparent.fill",
                urlScheme: urlScheme
            )
        ]

        combined.append(contentsOf: proceduralExtras)
        return combined
    }

    /// Returns the default selection used before a user saves custom preferences.
    public func defaultSelection(
        appDisplayName: String? = nil,
        urlScheme: String? = nil
    ) -> THLTVTopShelfSelection {
        let allPresets = presets(appDisplayName: appDisplayName, urlScheme: urlScheme)
        let defaultPreset = allPresets.first(where: { $0.style == .carousel }) ?? allPresets.first(where: { $0.style != .appOriginal }) ?? allPresets.first
        let items = defaultPreset?.items ?? []
        return THLTVTopShelfSelection(
            style: defaultPreset?.style ?? .carousel,
            imageShape: defaultPreset?.imageShape ?? .hdtv,
            sectionTitle: defaultPreset?.sectionTitle ?? "糖葫芦精选",
            selectedItemIDs: items.map(\.id),
            selectedItems: items,
            selectedPresetID: defaultPreset?.id
        )
    }

    private func normalizedBrandPrefix(_ appDisplayName: String?) -> String {
        guard let raw = appDisplayName?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            return ""
        }
        return "\(raw) · "
    }

    private func makeProceduralItem(
        id: String,
        title: String,
        subtitle: String,
        badge: String,
        category: String,
        artworkStyle: THLTVTopShelfArtworkStyle,
        symbolName: String,
        urlScheme: String?
    ) -> THLTVTopShelfItem {
        let deepLink: String?
        let playLink: String?
        if let scheme = urlScheme?.trimmingCharacters(in: .whitespacesAndNewlines), !scheme.isEmpty {
            deepLink = "\(scheme)://topshelf/item/\(id)"
            playLink = "\(scheme)://topshelf/play/\(id)"
        } else {
            deepLink = nil
            playLink = nil
        }

        return THLTVTopShelfItem(
            id: id,
            title: title,
            subtitle: subtitle,
            badge: badge,
            category: category,
            imageURLString: nil,
            bundledImageName: nil,
            cachedImageFileName: nil,
            artworkStyle: artworkStyle,
            symbolName: symbolName,
            deepLinkPath: deepLink,
            playActionPath: playLink,
            isBuiltIn: true
        )
    }
}
