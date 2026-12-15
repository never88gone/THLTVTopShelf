import Foundation

/// Persisted user selection shared between the host tvOS app and its Top Shelf Extension.
public struct THLTVTopShelfSelection: Codable, Equatable, Sendable {
    public var style: THLTVTopShelfStyle
    public var imageShape: THLTVTopShelfImageShape
    public var sectionTitle: String
    public var selectedItemIDs: [String]
    public var selectedItems: [THLTVTopShelfItem]
    public var selectedPresetID: String?
    public var updatedAt: Date

    public init(
        style: THLTVTopShelfStyle = .sectioned,
        imageShape: THLTVTopShelfImageShape = .hdtv,
        sectionTitle: String = "精选推荐",
        selectedItemIDs: [String] = [],
        selectedItems: [THLTVTopShelfItem] = [],
        selectedPresetID: String? = nil,
        updatedAt: Date = Date()
    ) {
        self.style = style
        self.imageShape = imageShape
        self.sectionTitle = sectionTitle
        self.selectedItemIDs = selectedItemIDs
        self.selectedItems = selectedItems
        self.selectedPresetID = selectedPresetID
        self.updatedAt = updatedAt
    }
}
