import Foundation

/// Represents a selectable tvOS App Icon option displayed in `THLTVAppIconPickerViewController`.
public struct THLTVAppIconOption: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public var title: String
    public var subtitle: String
    /// Alternate icon name registered in the host app's Info.plist (`CFBundleAlternateIcons`).
    /// Pass `nil` to represent the primary default App Icon.
    public var alternateIconName: String?
    /// Optional image name in the host app bundle used to preview this icon in the picker.
    public var previewImageName: String?
    /// Optional bundled image file name inside THLTVTopShelf resources for preview.
    public var bundledPreviewImageName: String?

    public init(
        id: String,
        title: String,
        subtitle: String = "",
        alternateIconName: String? = nil,
        previewImageName: String? = nil,
        bundledPreviewImageName: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.alternateIconName = alternateIconName
        self.previewImageName = previewImageName
        self.bundledPreviewImageName = bundledPreviewImageName
    }
}
