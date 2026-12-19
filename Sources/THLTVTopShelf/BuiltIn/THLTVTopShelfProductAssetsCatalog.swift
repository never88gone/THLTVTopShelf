import Foundation

/// Curated catalog of real Top Shelf banner artworks collected from the THL Product suite
/// and bundled directly inside the THLTVTopShelf framework.
public final class THLTVTopShelfProductAssetsCatalog {
    public init() {}

    /// Returns all 25 bundled real Top Shelf items (19 THL Product + 6 curated multi-theme artworks).
    public func items(urlScheme: String? = nil) -> [THLTVTopShelfItem] {
        return [
            makeBundledItem(
                id: "product.thlglass",
                title: "糖葫芦流光玻璃",
                subtitle: "幻彩紫青霓虹 · 通透立体玻璃糖葫芦精选横幅",
                badge: "新款",
                category: "精选视觉",
                fileName: "ts_thlglass.jpg",
                artworkStyle: .cyberNeon,
                symbolName: "sparkles.tv.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlemerald",
                title: "糖葫芦翡翠玻璃",
                subtitle: "深邃墨绿光影 · 晶莹播放三角糖葫芦精选横幅",
                badge: "新款",
                category: "精选视觉",
                fileName: "ts_thlemerald.jpg",
                artworkStyle: .emeraldForest,
                symbolName: "play.circle.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thltvcat",
                title: "糖葫芦影猫",
                subtitle: "大屏聚合观影 · 影猫专属 Top Shelf 横幅",
                badge: "影音",
                category: "糖葫芦影音",
                fileName: "ts_thltvcat.jpg",
                artworkStyle: .auroraCinema,
                symbolName: "tv.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thldytv",
                title: "糖葫芦短视频",
                subtitle: "客厅大屏刷短视频 · 标准版 Top Shelf",
                badge: "视频",
                category: "糖葫芦影音",
                fileName: "ts_thldytv.jpg",
                artworkStyle: .crimsonSpotlight,
                symbolName: "play.tv.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thltttv",
                title: "糖葫芦 TTTV",
                subtitle: "精选流媒体频道 · TTTV 专属横幅",
                badge: "频道",
                category: "糖葫芦影音",
                fileName: "ts_thltttv.jpg",
                artworkStyle: .goldenStage,
                symbolName: "play.rectangle.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlredguo",
                title: "糖葫芦红果",
                subtitle: "热门短剧与剧集 · 红果正式版横幅",
                badge: "短剧",
                category: "糖葫芦影音",
                fileName: "ts_thlredguo.jpg",
                artworkStyle: .crimsonSpotlight,
                symbolName: "flame.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thldance",
                title: "糖葫芦律动",
                subtitle: "客厅体感健身与舞蹈 · THLDance 横幅",
                badge: "运动",
                category: "娱乐互动",
                fileName: "ts_thldance.jpg",
                artworkStyle: .cyberNeon,
                symbolName: "figure.dance",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlmusic_qs",
                title: "糖葫芦音乐 · 汽水",
                subtitle: "大屏 Hi-Fi 歌词氛围 · 汽水主题横幅",
                badge: "音乐",
                category: "糖葫芦音乐",
                fileName: "ts_thlmusic_qs.jpg",
                artworkStyle: .oceanHorizon,
                symbolName: "music.note",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlmusic_qq",
                title: "糖葫芦音乐 · 绿钻风",
                subtitle: "客厅环绕音乐厅 · QQ 音乐风主题横幅",
                badge: "音乐",
                category: "糖葫芦音乐",
                fileName: "ts_thlmusic_qq.jpg",
                artworkStyle: .emeraldForest,
                symbolName: "music.note.list",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlmusic_wy",
                title: "糖葫芦音乐 · 黑胶风",
                subtitle: "云村黑胶唱片质感 · 网易风主题横幅",
                badge: "音乐",
                category: "糖葫芦音乐",
                fileName: "ts_thlmusic_wy.jpg",
                artworkStyle: .crimsonSpotlight,
                symbolName: "opticaldisc.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.hsbbrowser",
                title: "糖葫芦浏览器",
                subtitle: "专为 Apple TV 遥控器优化的大屏浏览器",
                badge: "浏览器",
                category: "浏览器与网络",
                fileName: "ts_hsbbrowser.jpg",
                artworkStyle: .midnightStar,
                symbolName: "safari.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.hsbbrowser_pro",
                title: "糖葫芦浏览器 Pro",
                subtitle: "专业增强版大屏浏览器 Top Shelf 横幅",
                badge: "Pro",
                category: "浏览器与网络",
                fileName: "ts_hsbbrowser_pro.jpg",
                artworkStyle: .goldenStage,
                symbolName: "crown.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.hsbbrowser_appstore",
                title: "糖葫芦浏览器商店版",
                subtitle: "App Store 官方发行版浏览器横幅",
                badge: "商店版",
                category: "浏览器与网络",
                fileName: "ts_hsbbrowser_appstore.jpg",
                artworkStyle: .auroraCinema,
                symbolName: "globe",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.hsbiptv",
                title: "糖葫芦 IPTV",
                subtitle: "电视直播与自定义播放源 Top Shelf 横幅",
                badge: "直播",
                category: "糖葫芦影音",
                fileName: "ts_hsbiptv.jpg",
                artworkStyle: .arcadePulse,
                symbolName: "antenna.radiowaves.left.and.right",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.hsbsmb",
                title: "糖葫芦 SMB 媒体库",
                subtitle: "局域网 NAS / SMB 极速直连观影横幅",
                badge: "NAS",
                category: "工具与投屏",
                fileName: "ts_hsbsmb.jpg",
                artworkStyle: .oceanHorizon,
                symbolName: "externaldrive.connected.to.line.below.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlhosts",
                title: "糖葫芦 Hosts",
                subtitle: "tvOS 网络与 Hosts 快捷配置工具横幅",
                badge: "工具",
                category: "工具与投屏",
                fileName: "ts_thlhosts.jpg",
                artworkStyle: .minimalGeo,
                symbolName: "network",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlairplay",
                title: "糖葫芦 AirPlay 投屏",
                subtitle: "无线投屏与音视频串流接收横幅",
                badge: "投屏",
                category: "工具与投屏",
                fileName: "ts_thlairplay.jpg",
                artworkStyle: .auroraCinema,
                symbolName: "airplayvideo",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlblbl",
                title: "糖葫芦干杯",
                subtitle: "暖色系小电视干杯弹幕 · 干杯客户端 Top Shelf",
                badge: "干杯",
                category: "糖葫芦影音",
                fileName: "ts_thlblbl.jpg",
                artworkStyle: .warmLounge,
                symbolName: "sparkles.tv.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "product.thlreel",
                title: "糖葫芦 Reel",
                subtitle: "跨端网盘与 NAS 云播 · 糖葫芦 Reel Top Shelf",
                badge: "Reel",
                category: "糖葫芦影音",
                fileName: "ts_thlreel.jpg",
                artworkStyle: .cyberNeon,
                symbolName: "play.rectangle.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "theme.gold_cinema",
                title: "黑金丝绸流光",
                subtitle: "曜石黑与香槟金丝绒曲面光影壁纸",
                badge: "黑金",
                category: "精选主题",
                fileName: "ts_thlgold_cinema.jpg",
                artworkStyle: .goldenStage,
                symbolName: "crown.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "theme.morandi",
                title: "建筑斜阳质感",
                subtitle: "清水混凝土与午后金色斜阳摄影壁纸",
                badge: "建筑",
                category: "精选主题",
                fileName: "ts_thlmorandi.jpg",
                artworkStyle: .minimalGeo,
                symbolName: "sun.max.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "theme.pixel_retro",
                title: "极光液态玻璃",
                subtitle: "3D 蓝紫翡翠液态玻璃极光波浪壁纸",
                badge: "极光",
                category: "精选主题",
                fileName: "ts_thlpixel_retro.jpg",
                artworkStyle: .arcadePulse,
                symbolName: "sparkles",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "theme.ink_wash",
                title: "水墨云海烟岚",
                subtitle: "淡墨远山层峦与晨雾宣纸意境壁纸",
                badge: "水墨",
                category: "精选主题",
                fileName: "ts_thlink_wash.jpg",
                artworkStyle: .warmLounge,
                symbolName: "cloud.fog.fill",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "theme.cosmos",
                title: "冰川深海丝绸",
                subtitle: "冰川极光与深海幽蓝丝绸曲面壁纸",
                badge: "冰川",
                category: "精选主题",
                fileName: "ts_thlclock_flip.jpg",
                artworkStyle: .midnightStar,
                symbolName: "snowflake",
                urlScheme: urlScheme
            ),
            makeBundledItem(
                id: "theme.sunset_horizon",
                title: "日落熔金沙丘",
                subtitle: "暮光暖橙与金色沙漠沙丘曲线光影",
                badge: "落日",
                category: "精选主题",
                fileName: "ts_thlclock_dial_horizon.jpg",
                artworkStyle: .warmLounge,
                symbolName: "sun.horizon.fill",
                urlScheme: urlScheme
            )
        ]
    }

    private func makeBundledItem(
        id: String,
        title: String,
        subtitle: String,
        badge: String,
        category: String,
        fileName: String,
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
            bundledImageName: fileName,
            cachedImageFileName: nil,
            artworkStyle: artworkStyle,
            symbolName: symbolName,
            deepLinkPath: deepLink,
            playActionPath: playLink,
            isBuiltIn: true
        )
    }
}
