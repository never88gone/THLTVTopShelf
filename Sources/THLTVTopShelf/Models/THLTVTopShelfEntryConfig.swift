import Foundation

/// Customizable Top Shelf card entry metadata and deep-link routing configuration.
public struct THLTVTopShelfEntryConfig: Codable, Equatable, Hashable, Sendable {
    /// Enables displaying custom card title/actions even on built-in artworks.
    public var enabled: Bool
    /// Optional custom title overriding the selected item's default title.
    public var customTitle: String
    /// Optional custom subtitle/summary shown in carousel actions/details styles.
    public var customSubtitle: String
    /// Optional badge/context title shown above the card title.
    public var customBadge: String
    /// Deep-link path triggered when selecting a card or "More Info".
    public var deepLinkPath: String
    /// Deep-link path triggered when pressing Play / "Watch Now".
    public var playActionPath: String

    public init(
        enabled: Bool = false,
        customTitle: String = "",
        customSubtitle: String = "",
        customBadge: String = "",
        deepLinkPath: String = "detail/featured",
        playActionPath: String = "play/featured"
    ) {
        self.enabled = enabled
        self.customTitle = customTitle
        self.customSubtitle = customSubtitle
        self.customBadge = customBadge
        self.deepLinkPath = deepLinkPath
        self.playActionPath = playActionPath
    }

    private enum CodingKeys: String, CodingKey {
        case enabled
        case customTitle
        case customSubtitle
        case customBadge
        case deepLinkPath
        case playActionPath
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? false
        self.customTitle = try container.decodeIfPresent(String.self, forKey: .customTitle) ?? ""
        self.customSubtitle = try container.decodeIfPresent(String.self, forKey: .customSubtitle) ?? ""
        self.customBadge = try container.decodeIfPresent(String.self, forKey: .customBadge) ?? ""
        self.deepLinkPath = try container.decodeIfPresent(String.self, forKey: .deepLinkPath) ?? "detail/featured"
        self.playActionPath = try container.decodeIfPresent(String.self, forKey: .playActionPath) ?? "play/featured"
    }
}
