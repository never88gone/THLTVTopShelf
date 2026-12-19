import Foundation

/// Represents a single displayable item in the tvOS Top Shelf.
public struct THLTVTopShelfItem: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public var title: String
    public var subtitle: String
    public var badge: String?
    public var category: String
    public var mediaKind: THLTVTopShelfMediaKind
    public var imageURLString: String?
    public var videoURLString: String?
    public var bundledImageName: String?
    public var bundledVideoName: String?
    public var cachedImageFileName: String?
    public var cachedVideoFileName: String?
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
        mediaKind: THLTVTopShelfMediaKind = .image,
        imageURLString: String? = nil,
        videoURLString: String? = nil,
        bundledImageName: String? = nil,
        bundledVideoName: String? = nil,
        cachedImageFileName: String? = nil,
        cachedVideoFileName: String? = nil,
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
        self.mediaKind = mediaKind
        self.imageURLString = imageURLString
        self.videoURLString = videoURLString
        self.bundledImageName = bundledImageName
        self.bundledVideoName = bundledVideoName
        self.cachedImageFileName = cachedImageFileName
        self.cachedVideoFileName = cachedVideoFileName
        self.artworkStyle = artworkStyle
        self.symbolName = symbolName
        self.deepLinkPath = deepLinkPath
        self.playActionPath = playActionPath
        self.isBuiltIn = isBuiltIn
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case subtitle
        case badge
        case category
        case mediaKind
        case imageURLString
        case videoURLString
        case bundledImageName
        case bundledVideoName
        case cachedImageFileName
        case cachedVideoFileName
        case artworkStyle
        case symbolName
        case deepLinkPath
        case playActionPath
        case isBuiltIn
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.subtitle = try container.decodeIfPresent(String.self, forKey: .subtitle) ?? ""
        self.badge = try container.decodeIfPresent(String.self, forKey: .badge)
        self.category = try container.decodeIfPresent(String.self, forKey: .category) ?? "精选"
        let decodedKind = try container.decodeIfPresent(THLTVTopShelfMediaKind.self, forKey: .mediaKind)
        self.imageURLString = try container.decodeIfPresent(String.self, forKey: .imageURLString)
        self.videoURLString = try container.decodeIfPresent(String.self, forKey: .videoURLString)
        self.bundledImageName = try container.decodeIfPresent(String.self, forKey: .bundledImageName)
        self.bundledVideoName = try container.decodeIfPresent(String.self, forKey: .bundledVideoName)
        self.cachedImageFileName = try container.decodeIfPresent(String.self, forKey: .cachedImageFileName)
        self.cachedVideoFileName = try container.decodeIfPresent(String.self, forKey: .cachedVideoFileName)
        self.artworkStyle = try container.decodeIfPresent(THLTVTopShelfArtworkStyle.self, forKey: .artworkStyle)
        self.symbolName = try container.decodeIfPresent(String.self, forKey: .symbolName)
        self.deepLinkPath = try container.decodeIfPresent(String.self, forKey: .deepLinkPath)
        self.playActionPath = try container.decodeIfPresent(String.self, forKey: .playActionPath)
        self.isBuiltIn = try container.decodeIfPresent(Bool.self, forKey: .isBuiltIn) ?? false
        if let decodedKind {
            self.mediaKind = decodedKind
        } else if (self.videoURLString?.isEmpty == false)
                    || (self.cachedVideoFileName?.isEmpty == false)
                    || (self.bundledVideoName?.isEmpty == false) {
            self.mediaKind = .video
        } else {
            self.mediaKind = .image
        }
    }
}
