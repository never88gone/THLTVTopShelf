import Foundation

/// A ready-to-use Top Shelf preset bundle combining style, aspect ratio, and curated items.
public struct THLTVTopShelfPreset: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public var name: String
    public var subtitle: String
    public var badge: String?
    public var style: THLTVTopShelfStyle
    public var imageShape: THLTVTopShelfImageShape
    public var sectionTitle: String
    public var symbolName: String
    public var artworkStyle: THLTVTopShelfArtworkStyle
    public var items: [THLTVTopShelfItem]

    public init(
        id: String,
        name: String,
        subtitle: String,
        badge: String? = nil,
        style: THLTVTopShelfStyle,
        imageShape: THLTVTopShelfImageShape,
        sectionTitle: String,
        symbolName: String,
        artworkStyle: THLTVTopShelfArtworkStyle,
        items: [THLTVTopShelfItem]
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.badge = badge
        self.style = style
        self.imageShape = imageShape
        self.sectionTitle = sectionTitle
        self.symbolName = symbolName
        self.artworkStyle = artworkStyle
        self.items = items
    }
}
