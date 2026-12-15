import Foundation

/// Represents a single displayable item in the tvOS Top Shelf.
public struct THLTVTopShelfItem: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public var title: String
    public var subtitle: String
    public var badge: String?
    public var category: String
    public var imageURLString: String?
    public var bundledImageName: String?
    public var cachedImageFileName: String?
    public var artworkStyle: THLTVTopShelfArtworkStyle?
    public var symbolName: String?
    public var deepLinkPath: String?
    public var playActionPath: String?
    public var isBuiltIn: Bool

    public init(
        id: String,
        title: String,
        subtitle: String,
        badge: String? = nil,
        category: String = "精选",
        imageURLString: String? = nil,
        bundledImageName: String? = nil,
        cachedImageFileName: String? = nil,
        artworkStyle: THLTVTopShelfArtworkStyle? = .auroraCinema,
        symbolName: String? = "sparkles.tv",
        deepLinkPath: String? = nil,
        playActionPath: String? = nil,
        isBuiltIn: Bool = false
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.badge = badge
        self.category = category
        self.imageURLString = imageURLString
        self.bundledImageName = bundledImageName
        self.cachedImageFileName = cachedImageFileName
        self.artworkStyle = artworkStyle
        self.symbolName = symbolName
        self.deepLinkPath = deepLinkPath
        self.playActionPath = playActionPath
        self.isBuiltIn = isBuiltIn
    }
}
