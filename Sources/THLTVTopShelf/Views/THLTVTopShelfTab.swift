import Foundation

/// Top-level tabs displayed in the header of the Top Shelf setup screen.
public enum THLTVTopShelfTab: Int, CaseIterable, Sendable {
    /// Full-screen multi-item image and video carousel (`TVTopShelfCarouselContent`).
    case carousel
    /// Widescreen inset banner (`TVTopShelfInsetContent`).
    case inset
    /// Multi-card sectioned shelf with configurable aspect ratio (`TVTopShelfSectionedContent`).
    case sectioned
    /// Upload local/remote images and videos to Top Shelf.
    case upload
    /// Restore host app's built-in static or custom Top Shelf.
    case appOriginal

    /// Title shown inside the top tab bar.
    public var title: String {
        switch self {
        case .carousel:
            return "全屏轮播"
        case .inset:
            return "横幅展示"
        case .sectioned:
            return "卡片入口"
        case .upload:
            return "上传图片/视频"
        case .appOriginal:
            return "App 原版"
        }
    }

    /// SF Symbol name accompanying the tab title.
    public var symbolName: String {
        switch self {
        case .carousel:
            return "play.rectangle.on.rectangle.fill"
        case .inset:
            return "rectangle.inset.filled"
        case .sectioned:
            return "square.grid.2x2.fill"
        case .upload:
            return "icloud.and.arrow.up.fill"
        case .appOriginal:
            return "app.badge.checkmark.fill"
        }
    }

    /// Maps a style back to its corresponding header tab.
    public static func fromStyle(_ style: THLTVTopShelfStyle) -> THLTVTopShelfTab {
        switch style {
        case .carousel:
            return .carousel
        case .inset:
            return .inset
        case .sectioned:
            return .sectioned
        case .appOriginal:
            return .appOriginal
        }
    }
}
