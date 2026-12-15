import Foundation

/// Provides built-in Top Shelf presets and curated items so any tvOS app works out of the box.
public final class THLTVTopShelfBuiltInCatalog {
    public init() {}

    /// Returns all built-in ready-to-use Top Shelf presets customized for an optional host app name.
    public func presets(
        appDisplayName: String? = nil,
        urlScheme: String? = nil
    ) -> [THLTVTopShelfPreset] {
        let brandPrefix = normalizedBrandPrefix(appDisplayName)
        let items = allBuiltInItems(appDisplayName: appDisplayName, urlScheme: urlScheme)

        let cinemaItems = Array(items.prefix(5))
        let posterItems = items.filter {
            ["builtin.midnight", "builtin.golden", "builtin.crimson", "builtin.aurora", "builtin.emerald"].contains($0.id)
        }
        let squareItems = items.filter {
            ["builtin.arcade", "builtin.cyber", "builtin.minimal", "builtin.lounge", "builtin.ocean"].contains($0.id)
        }
        let insetItems = Array(items.prefix(3))
        let carouselItems = Array(items.prefix(4))

        return [
            THLTVTopShelfPreset(
                id: "preset.aurora_sectioned",
                name: "极光影院卡片",
                subtitle: "16:9 宽屏卡片分组，适合影视与综合大屏应用",
                badge: "推荐",
                style: .sectioned,
                imageShape: .hdtv,
                sectionTitle: "\(brandPrefix)精选推荐",
                symbolName: "sparkles.tv.fill",
                artworkStyle: .auroraCinema,
                items: cinemaItems
            ),
            THLTVTopShelfPreset(
                id: "preset.poster_gallery",
                name: "电影海报画廊",
                subtitle: "2:3 竖版海报阵列，突出剧集与内容封面",
                badge: "经典",
                style: .sectioned,
                imageShape: .poster,
                sectionTitle: "\(brandPrefix)热门海报",
                symbolName: "film.stack.fill",
                artworkStyle: .goldenStage,
                items: posterItems
            ),
            THLTVTopShelfPreset(
                id: "preset.square_hub",
                name: "方形快捷入口",
                subtitle: "1:1 方形图标卡片，适合音乐、工具与游戏入口",
                badge: "紧凑",
                style: .sectioned,
                imageShape: .square,
                sectionTitle: "\(brandPrefix)快速直达",
                symbolName: "square.grid.2x2.fill",
                artworkStyle: .arcadePulse,
                items: squareItems
            ),
            THLTVTopShelfPreset(
                id: "preset.inset_banner",
                name: "宽屏沉浸横幅",
                subtitle: "Inset 横幅轮播，主屏幕顶部大画幅视觉焦点",
                badge: "大气",
                style: .inset,
                imageShape: .hdtv,
                sectionTitle: "\(brandPrefix)今日焦点",
                symbolName: "rectangle.inset.filled",
                artworkStyle: .oceanHorizon,
                items: insetItems
            ),
            THLTVTopShelfPreset(
                id: "preset.fullscreen_carousel",
                name: "全屏焦点轮播",
                subtitle: "Carousel 全屏展示，支持主标题摘要与直达操作",
                badge: "沉浸",
                style: .carousel,
                imageShape: .hdtv,
                sectionTitle: "\(brandPrefix)焦点视界",
                symbolName: "play.rectangle.on.rectangle.fill",
                artworkStyle: .cyberNeon,
                items: carouselItems
            )
        ]
    }

    /// Returns all built-in Top Shelf items available for individual selection.
    public func allBuiltInItems(
        appDisplayName: String? = nil,
        urlScheme: String? = nil
    ) -> [THLTVTopShelfItem] {
        let brandPrefix = normalizedBrandPrefix(appDisplayName)
        return [
            makeBuiltInItem(
                id: "builtin.aurora",
                title: "\(brandPrefix)极光视界",
                subtitle: "沉浸大屏推荐 · 每日精选内容直达",
                badge: "4K HDR",
                category: "影院精选",
                artworkStyle: .auroraCinema,
                symbolName: "sparkles.tv.fill",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.cyber",
                title: "霓虹潮流榜",
                subtitle: "高能热播与潮流精选实时更新",
                badge: "热门",
                category: "潮流推荐",
                artworkStyle: .cyberNeon,
                symbolName: "bolt.circle.fill",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.midnight",
                title: "深夜影院",
                subtitle: "静谧低光氛围 · 舒适客厅观影体验",
                badge: "夜间",
                category: "氛围主题",
                artworkStyle: .midnightStar,
                symbolName: "moon.stars.fill",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.lounge",
                title: "暖阳客厅",
                subtitle: "柔和温暖色调 · 全家共享精彩时光",
                badge: "家庭",
                category: "氛围主题",
                artworkStyle: .warmLounge,
                symbolName: "sun.horizon.fill",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.minimal",
                title: "极简几何空间",
                subtitle: "克制留白与高级灰阶 · 百搭各类主屏",
                badge: "极简",
                category: "设计美学",
                artworkStyle: .minimalGeo,
                symbolName: "cube.transparent.fill",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.arcade",
                title: "畅玩大厅",
                subtitle: "一键进入互动娱乐与精彩频道",
                badge: "互动",
                category: "娱乐频道",
                artworkStyle: .arcadePulse,
                symbolName: "gamecontroller.fill",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.ocean",
                title: "蔚蓝地平线",
                subtitle: "开阔通透的海洋蓝视觉主题卡片",
                badge: "精选",
                category: "自然风景",
                artworkStyle: .oceanHorizon,
                symbolName: "water.waves",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.golden",
                title: "典藏金幕",
                subtitle: "黑金殿堂质感 · 呈现重磅经典内容",
                badge: "典藏",
                category: "影院精选",
                artworkStyle: .goldenStage,
                symbolName: "crown.fill",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.emerald",
                title: "森氧静界",
                subtitle: "清新翡翠绿光影 · 舒缓大屏视觉体验",
                badge: "治愈",
                category: "自然风景",
                artworkStyle: .emeraldForest,
                symbolName: "leaf.fill",
                urlScheme: urlScheme
            ),
            makeBuiltInItem(
                id: "builtin.crimson",
                title: "首映聚光灯",
                subtitle: "绯红舞台焦距 · 聚焦最新上新动态",
                badge: "上新",
                category: "首映推荐",
                artworkStyle: .crimsonSpotlight,
                symbolName: "flame.fill",
                urlScheme: urlScheme
            )
        ]
    }

    /// Returns the default selection used before a user saves custom preferences.
    public func defaultSelection(
        appDisplayName: String? = nil,
        urlScheme: String? = nil
    ) -> THLTVTopShelfSelection {
        let defaultPreset = presets(appDisplayName: appDisplayName, urlScheme: urlScheme).first
        let items = defaultPreset?.items ?? []
        return THLTVTopShelfSelection(
            style: defaultPreset?.style ?? .sectioned,
            imageShape: defaultPreset?.imageShape ?? .hdtv,
            sectionTitle: defaultPreset?.sectionTitle ?? "精选推荐",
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

    private func makeBuiltInItem(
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
            cachedImageFileName: nil,
            artworkStyle: artworkStyle,
            symbolName: symbolName,
            deepLinkPath: deepLink,
            playActionPath: playLink,
            isBuiltIn: true
        )
    }
}
