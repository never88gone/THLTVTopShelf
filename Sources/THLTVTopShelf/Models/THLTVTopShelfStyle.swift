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
            return "App 原版"
        case .sectioned:
            return "卡片分组"
        case .inset:
            return "内嵌横幅"
        case .carousel:
            return "全屏轮播"
        }
    }

    /// Concise description for tvOS users.
    public var subtitle: String {
        switch self {
        case .appOriginal:
            return "保留并使用 App 原本自带的默认 Top Shelf"
        case .sectioned:
            return "经典多卡片横向陈列，支持切换比例"
        case .inset:
            return "大尺寸宽屏横幅展示，聚焦视觉冲击"
        case .carousel:
            return "沉浸式全屏海报轮播，附带详情摘要"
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
