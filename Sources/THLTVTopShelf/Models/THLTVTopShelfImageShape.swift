import Foundation
import CoreGraphics
import TVServices

/// Card aspect ratio for Sectioned Top Shelf items.
public enum THLTVTopShelfImageShape: String, Codable, CaseIterable, Sendable {
    case hdtv
    case poster
    case square

    /// Display name shown in the picker UI.
    public var displayName: String {
        switch self {
        case .hdtv:
            return "16:9 横卡"
        case .poster:
            return "2:3 竖版海报"
        case .square:
            return "1:1 正方形"
        }
    }

    /// Short description shown under the title.
    public var subtitle: String {
        switch self {
        case .hdtv:
            return "适合影视剧集、横版封面"
        case .poster:
            return "适合电影海报、竖版封面"
        case .square:
            return "适合音乐专辑、游戏图标"
        }
    }

    /// SF Symbol icon for the shape card.
    public var symbolName: String {
        switch self {
        case .hdtv:
            return "rectangle.fill"
        case .poster:
            return "rectangle.portrait.fill"
        case .square:
            return "square.fill"
        }
    }

    /// Width / height ratio.
    public var aspectRatio: CGFloat {
        switch self {
        case .hdtv:
            return 16.0 / 9.0
        case .poster:
            return 2.0 / 3.0
        case .square:
            return 1.0
        }
    }

    /// Standard tvOS rendering pixel size for Sectioned items.
    public var artworkPixelSize: CGSize {
        switch self {
        case .hdtv:
            return CGSize(width: 1120, height: 630)
        case .poster:
            return CGSize(width: 600, height: 900)
        case .square:
            return CGSize(width: 800, height: 800)
        }
    }

    /// Maps to Apple's TVTopShelfSectionedItem.ImageShape.
    public var tvTopShelfImageShape: TVTopShelfSectionedItem.ImageShape {
        switch self {
        case .hdtv:
            return .hdtv
        case .poster:
            return .poster
        case .square:
            return .square
        }
    }
}
