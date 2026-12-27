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
                name: "恢复 App 默认",
                subtitle: "保留并使用应用原本自带的桌面顶部展示效果",
                badge: "默认",
                style: .appOriginal,
                imageShape: .hdtv,
                sectionTitle: "\(brandPrefix)默认桌面",
                symbolName: "app.badge.checkmark.fill",
                artworkStyle: .minimalGeo,
                items: []
            ),
            THLTVTopShelfPreset(
                id: "preset.thl_inset_banner",
                name: "糖葫芦精选横幅",
                subtitle: "宽屏大横幅展示 · 清晰大气地呈现应用核心海报",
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

    /// Returns all built-in Top Shelf items (product artworks, live clock themes, dynamic clock video, and vector themes).
    public func allBuiltInItems(
        appDisplayName: String? = nil,
        urlScheme: String? = nil
    ) -> [THLTVTopShelfItem] {
        let productItems = productCatalog.items(urlScheme: urlScheme)
        let brandPrefix = normalizedBrandPrefix(appDisplayName)

        let liveClockAndVideoItems: [THLTVTopShelfItem] = [
            makeProceduralItem(
                id: "builtin.clock.flip",
                title: "经典翻页时钟",
                subtitle: "每次加载自动显示当前系统日期与时间",
                badge: "实时时间",
                category: "实时时钟",
                artworkStyle: .clockFlip,
                symbolName: "clock.fill",
                urlScheme: urlScheme
            ),
            makeProceduralItem(
                id: "builtin.clock.analog",
                title: "极简流光机械表盘",
                subtitle: "指针按当前时间精准转动并显示日期",
                badge: "实时时间",
                category: "实时时钟",
                artworkStyle: .clockAnalog,
                symbolName: "clock.circle.fill",
                urlScheme: urlScheme
            ),
            makeProceduralItem(
                id: "builtin.clock.cyber",
                title: "赛博霓虹数字钟",
                subtitle: "深紫霓虹数字时刻与公历日期看板",
                badge: "实时时间",
                category: "实时时钟",
                artworkStyle: .clockCyber,
                symbolName: "digitalcrown.horizontal.arrow.clockwise.fill",
                urlScheme: urlScheme
            ),
            makeProceduralItem(
                id: "builtin.clock.calendar",
                title: "大字日历时钟看板",
                subtitle: "醒目月日历卡配当下精准时间",
                badge: "实时时间",
                category: "实时时钟",
                artworkStyle: .clockCalendar,
                symbolName: "calendar.badge.clock",
                urlScheme: urlScheme
            ),
            THLTVTopShelfItem(
                id: "builtin.clock.video",
                title: "动态走秒机械表盘",
                subtitle: "桌面全屏轮播播放秒针流畅走动动画",
                badge: "视频轮播",
                category: "动态时钟",
                mediaKind: .video,
                bundledImageName: "ts_thlclock_dial.jpg",
                bundledVideoName: "ts_clock_video.mp4",
                artworkStyle: .midnightStar,
                symbolName: "play.circle.fill",
                deepLinkPath: urlScheme.map { "\($0)://topshelf/item/builtin.clock.video" },
                playActionPath: urlScheme.map { "\($0)://topshelf/play/builtin.clock.video" },
                isBuiltIn: true
            ),
            makeLoopVideoItem(
                id: "builtin.dyn.koi_pond",
                title: "锦鲤清池游动",
                subtitle: "三尾锦鲤自在游弋与荷叶水波涟漪无缝循环",
                slug: "dyn_koi_pond",
                urlScheme: urlScheme
            ),
            makeLoopVideoItem(
                id: "builtin.dyn.abyssal_fish",
                title: "深海神殿群鱼",
                subtitle: "水下神殿热带鱼群穿梭与丁达尔光束流转",
                slug: "dyn_abyssal_fish",
                urlScheme: urlScheme
            ),
            makeLoopVideoItem(
                id: "builtin.dyn.arctic_aurora",
                title: "雪国极光温泉",
                subtitle: "雪夜温泉木屋热气升腾、波光涟漪与漫天飞雪",
                slug: "dyn_arctic_aurora",
                urlScheme: urlScheme
            ),
            makeLoopVideoItem(
                id: "builtin.dyn.sakura_breeze",
                title: "海滨樱吹雪铁道",
                subtitle: "夕阳海岸樱花瓣漫天飞舞与远海金波微动",
                slug: "dyn_sakura_breeze",
                urlScheme: urlScheme
            ),
            makeLoopVideoItem(
                id: "builtin.dyn.autumn_shrine",
                title: "神社红叶光瀑",
                subtitle: "古社鸟居红枫落叶纷飞与林间金色光瀑流淌",
                slug: "dyn_autumn_shrine",
                urlScheme: urlScheme
            )
        ]

        let newMultiThemes = productItems.filter { $0.id.hasPrefix("theme.") }
        let classicProducts = productItems.filter { !$0.id.hasPrefix("theme.") }
        let headProducts = Array(classicProducts.prefix(2))
        let tailProducts = Array(classicProducts.dropFirst(2))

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

        var combined: [THLTVTopShelfItem] = []
        combined.append(contentsOf: headProducts)
        combined.append(contentsOf: liveClockAndVideoItems)
        combined.append(contentsOf: newMultiThemes)
        combined.append(contentsOf: tailProducts)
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

    private func makeLoopVideoItem(
        id: String,
        title: String,
        subtitle: String,
        slug: String,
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
            badge: "循环动效",
            category: "动态壁纸",
            mediaKind: .video,
            bundledImageName: "ts_\(slug).jpg",
            bundledVideoName: "ts_\(slug).mp4",
            artworkStyle: .auroraCinema,
            symbolName: "play.circle.fill",
            deepLinkPath: deepLink,
            playActionPath: playLink,
            isBuiltIn: true
        )
    }
}
