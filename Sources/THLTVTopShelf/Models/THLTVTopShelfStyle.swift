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
            return "分栏切换"
        case .inset:
            return "卡片切换"
        case .carousel:
            return "全屏切换"
        }
    }

    /// Concise description for tvOS users.
    public var subtitle: String {
        switch self {
        case .appOriginal:
            return "还原 App 安装时自带的默认顶部栏"
        case .sectioned:
            return "按分类分栏横向陈列小卡，支持横卡、竖版海报与方图"
        case .inset:
            return "居中圆角大卡片左右轮播切换，保留两侧留白质感"
        case .carousel:
            return "16:9 整屏大图或视频轮播，支持多选左右全屏切换"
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
