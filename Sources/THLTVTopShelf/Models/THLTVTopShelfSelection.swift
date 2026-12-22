import Foundation

/// Persisted user selection shared between the host tvOS app and its Top Shelf Extension.
public struct THLTVTopShelfSelection: Codable, Equatable, Sendable {
    public var style: THLTVTopShelfStyle
    public var imageShape: THLTVTopShelfImageShape
    public var sectionTitle: String
    public var selectedItemIDs: [String]
    public var selectedItems: [THLTVTopShelfItem]
    public var selectedPresetID: String?
    public var carouselMode: THLTVTopShelfCarouselMode
    public var sectionGroupingEnabled: Bool
    public var entryConfig: THLTVTopShelfEntryConfig
    public var updatedAt: Date

    public init(
        style: THLTVTopShelfStyle = .sectioned,
        imageShape: THLTVTopShelfImageShape = .hdtv,
        sectionTitle: String = "精选推荐",
        selectedItemIDs: [String] = [],
        selectedItems: [THLTVTopShelfItem] = [],
        selectedPresetID: String? = nil,
        carouselMode: THLTVTopShelfCarouselMode = .pure,
        sectionGroupingEnabled: Bool = false,
        entryConfig: THLTVTopShelfEntryConfig = THLTVTopShelfEntryConfig(),
        updatedAt: Date = Date()
    ) {
        self.style = style
        self.imageShape = imageShape
        self.sectionTitle = sectionTitle
        self.selectedItemIDs = selectedItemIDs
        self.selectedItems = selectedItems
        self.selectedPresetID = selectedPresetID
        self.carouselMode = carouselMode
        self.sectionGroupingEnabled = sectionGroupingEnabled
        self.entryConfig = entryConfig
        self.updatedAt = updatedAt
    }

    private enum CodingKeys: String, CodingKey {
        case style
        case imageShape
        case sectionTitle
        case selectedItemIDs
        case selectedItems
        case selectedPresetID
        case carouselMode
        case sectionGroupingEnabled
        case entryConfig
        case updatedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.style = try container.decodeIfPresent(THLTVTopShelfStyle.self, forKey: .style) ?? .sectioned
        self.imageShape = try container.decodeIfPresent(THLTVTopShelfImageShape.self, forKey: .imageShape) ?? .hdtv
        self.sectionTitle = try container.decodeIfPresent(String.self, forKey: .sectionTitle) ?? "精选推荐"
        self.selectedItemIDs = try container.decodeIfPresent([String].self, forKey: .selectedItemIDs) ?? []
        self.selectedItems = try container.decodeIfPresent([THLTVTopShelfItem].self, forKey: .selectedItems) ?? []
        self.selectedPresetID = try container.decodeIfPresent(String.self, forKey: .selectedPresetID)
        self.carouselMode = try container.decodeIfPresent(THLTVTopShelfCarouselMode.self, forKey: .carouselMode) ?? .pure
        self.sectionGroupingEnabled = try container.decodeIfPresent(Bool.self, forKey: .sectionGroupingEnabled) ?? false
        self.entryConfig = try container.decodeIfPresent(THLTVTopShelfEntryConfig.self, forKey: .entryConfig) ?? THLTVTopShelfEntryConfig()
        self.updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }
}
