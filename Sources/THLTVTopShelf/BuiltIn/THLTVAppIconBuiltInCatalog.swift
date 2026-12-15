import Foundation

/// Curated catalog of 22 real Tanghulu tvOS App Icon options paired with bundled 5:3 previews.
public final class THLTVAppIconBuiltInCatalog {
    public init() {}

    /// Returns all 22 Tanghulu App Icon options configured with their alternate icon names and previews.
    public static func builtInDemoOptions() -> [THLTVAppIconOption] {
        [
            THLTVAppIconOption(
                id: "icon.primary",
                title: "流光玻璃（默认）",
                subtitle: "紫蓝渐变立体流光糖葫芦",
                alternateIconName: nil,
                bundledPreviewImageName: "icon_preview_primary.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.emerald",
                title: "翡翠玻璃",
                subtitle: "深邃墨绿播放三角糖葫芦",
                alternateIconName: "AppIconEmerald",
                bundledPreviewImageName: "icon_preview_emerald.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.redlook",
                title: "糖葫芦红果",
                subtitle: "绯红舞台聚光灯视觉",
                alternateIconName: "AppIconRedLook",
                bundledPreviewImageName: "icon_preview_redlook.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.redlook_tf",
                title: "糖葫芦红果 TF",
                subtitle: "TestFlight 定制版红果图标",
                alternateIconName: "AppIconRedLookTF",
                bundledPreviewImageName: "icon_preview_redlook_tf.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.cat",
                title: "糖葫芦影猫",
                subtitle: "炫彩霓虹三角播放标",
                alternateIconName: "AppIconCat",
                bundledPreviewImageName: "icon_preview_cat.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.dytv",
                title: "糖葫芦短视频",
                subtitle: "客厅大屏短视频标准图标",
                alternateIconName: "AppIconDYTV",
                bundledPreviewImageName: "icon_preview_dytv.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.dytv_tf",
                title: "糖葫芦短视频 TF",
                subtitle: "TestFlight 定制短视频图标",
                alternateIconName: "AppIconDYTVTF",
                bundledPreviewImageName: "icon_preview_dytv_tf.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.tttv",
                title: "糖葫芦 TTTV",
                subtitle: "流媒体霓虹 T 字标图标",
                alternateIconName: "AppIconTTTV",
                bundledPreviewImageName: "icon_preview_tttv.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.dance",
                title: "糖葫芦律动",
                subtitle: "活力粉青动感霓虹轮廓",
                alternateIconName: "AppIconDance",
                bundledPreviewImageName: "icon_preview_dance.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.dance_beta",
                title: "糖葫芦律动 Beta",
                subtitle: "动感霓虹 Beta 测试徽章",
                alternateIconName: "AppIconDanceBeta",
                bundledPreviewImageName: "icon_preview_dance_beta.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.music_qs",
                title: "糖葫芦汽水音乐",
                subtitle: "清爽薄荷汽水音符图标",
                alternateIconName: "AppIconMusicQS",
                bundledPreviewImageName: "icon_preview_music_qs.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.music_qq",
                title: "糖葫芦绿钻音乐",
                subtitle: "亮金高保真旋律音符",
                alternateIconName: "AppIconMusicQQ",
                bundledPreviewImageName: "icon_preview_music_qq.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.music_wy",
                title: "糖葫芦黑胶音乐",
                subtitle: "复古赤红黑胶唱片",
                alternateIconName: "AppIconMusicWY",
                bundledPreviewImageName: "icon_preview_music_wy.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.hosts",
                title: "糖葫芦 Hosts 蓝",
                subtitle: "深海蓝霓虹路由器线条",
                alternateIconName: "AppIconHosts",
                bundledPreviewImageName: "icon_preview_hosts.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.browser",
                title: "糖葫芦浏览器",
                subtitle: "极简蓝白表盘指针浏览器",
                alternateIconName: "AppIconBrowser",
                bundledPreviewImageName: "icon_preview_browser.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.iptv",
                title: "糖葫芦 IPTV",
                subtitle: "红果信号波段直播图标",
                alternateIconName: "AppIconIPTV",
                bundledPreviewImageName: "icon_preview_iptv.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.smb",
                title: "糖葫芦 SMB",
                subtitle: "局域网共享与文档图标",
                alternateIconName: "AppIconSMB",
                bundledPreviewImageName: "icon_preview_smb.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.airplay",
                title: "糖葫芦无线投屏",
                subtitle: "AirPlay 大屏双端互联",
                alternateIconName: "AppIconAirPlay",
                bundledPreviewImageName: "icon_preview_airplay.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.shiyue",
                title: "糖葫芦视悦",
                subtitle: "炫光暗黑双环糖葫芦",
                alternateIconName: "AppIconShiyue",
                bundledPreviewImageName: "icon_preview_shiyue.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.tvbox",
                title: "糖葫芦 TVBox",
                subtitle: "晴空蓝写实红果串图标",
                alternateIconName: "AppIconTVBox",
                bundledPreviewImageName: "icon_preview_tvbox.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.dict",
                title: "糖葫芦词典",
                subtitle: "萌趣书卷糖葫芦词典",
                alternateIconName: "AppIconDict",
                bundledPreviewImageName: "icon_preview_dict.jpg"
            ),
            THLTVAppIconOption(
                id: "icon.classic",
                title: "糖葫芦经典蓝",
                subtitle: "经典极简纯净蓝底串标",
                alternateIconName: "AppIconClassic",
                bundledPreviewImageName: "icon_preview_classic.jpg"
            )
        ]
    }
}
