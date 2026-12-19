import Foundation

/// Media type for a Top Shelf display item.
public enum THLTVTopShelfMediaKind: String, Codable, Hashable, Sendable {
    /// Static banner or poster image.
    case image
    /// Video preview item for full-screen carousel playback.
    case video
}
