import Foundation
import CoreGraphics
import TVServices

/// Top Shelf display style supported by tvOS.
public enum THLTVTopShelfStyle: String, Codable, CaseIterable, Sendable {
    case appOriginal
    case sectioned
    case inset
    case carousel

    /// Display name shown in the picker UI.
    public var displayName: String {
        switch self {
        case .appOriginal:
            return "默认样式"
        case .sectioned:
            return "多张小卡"
        case .inset:
            return "宽屏横幅"
        case .carousel:
            return "全屏轮播"
        }
    }

    /// Concise description for tvOS users.
    public var subtitle: String {
        switch self {
        case .appOriginal:
            return "还原 App 安装时自带的默认顶部栏"
        case .sectioned:
            return "顶部横向排列一排小卡片，可切换卡片比例"
        case .inset:
            return "桌面居中圆角大横幅，适合高清静态横图"
        case .carousel:
            return "整屏大图或动态视频，支持多选自动轮播"
        }
    }

    /// SF Symbol name representing this style.
    public var symbolName: String {
        switch self {
        case .appOriginal:
            return "app.badge.checkmark.fill"
        case .sectioned:
            return "rectangle.grid.3x2.fill"
        case .inset:
            return "rectangle.inset.filled"
        case .carousel:
            return "play.rectangle.on.rectangle.fill"
        }
    }

    /// Whether card aspect ratio selection applies to this style.
    public var supportsCustomImageShape: Bool {
        self == .sectioned
    }

    /// Whether this style uses the picker's selected item list.
    public var usesSelectedItems: Bool {
        self != .appOriginal
    }

    /// Recommended artwork pixel dimensions for the given image shape.
    public func recommendedArtworkSize(imageShape: THLTVTopShelfImageShape) -> CGSize {
        switch self {
        case .appOriginal, .inset:
            return CGSize(width: 1944, height: 608)
        case .sectioned:
            return imageShape.artworkPixelSize
        case .carousel:
            return CGSize(width: 1920, height: 1080)
        }
    }
}
