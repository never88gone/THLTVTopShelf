import UIKit

/// Centralized layout constants ensuring generous tvOS focus safe insets around every card list
/// so focused and scaled cards are never clipped by parent containers.
public final class THLTVTopShelfLayoutMetrics {
    /// Page horizontal safe margins for tvOS overscan compliance.
    public static let pageHorizontalInset: CGFloat = 80.0
    public static let pageTopInset: CGFloat = 56.0
    public static let pageBottomInset: CGFloat = 80.0

    /// Required top, left, bottom, right safe insets for every focusable card list.
    /// Guarantees focus zoom and drop shadow never clip against parent bounds.
    public static let cardListEdgeInsets = UIEdgeInsets(
        top: 40.0,
        left: 80.0,
        bottom: 44.0,
        right: 80.0
    )

    /// Spacing between adjacent cards inside horizontal lists.
    public static let cardInterItemSpacing: CGFloat = 44.0
    public static let cardLineSpacing: CGFloat = 44.0

    /// Standard card sizes.
    public static let presetCardSize = CGSize(width: 420.0, height: 184.0)
    public static let styleCardSize = CGSize(width: 460.0, height: 156.0)
    public static let shapeCardSize = CGSize(width: 400.0, height: 148.0)

    /// Item card dimensions tailored to each Top Shelf aspect ratio.
    public static func itemCardSize(for shape: THLTVTopShelfImageShape) -> CGSize {
        switch shape {
        case .hdtv:
            return CGSize(width: 448.0, height: 320.0)
        case .poster:
            return CGSize(width: 264.0, height: 436.0)
        case .square:
            return CGSize(width: 312.0, height: 376.0)
        }
    }

    /// Focus animation scale and elevation shadow metrics.
    public static let cardFocusedScale: CGFloat = 1.07
    public static let buttonFocusedScale: CGFloat = 1.06
    public static let cardCornerRadius: CGFloat = 22.0
    public static let focusedBorderWidth: CGFloat = 4.0
    public static let normalBorderWidth: CGFloat = 1.5
    public static let focusedShadowRadius: CGFloat = 26.0
    public static let focusedShadowOffset = CGSize(width: 0.0, height: 16.0)
    public static let focusedShadowOpacity: Float = 0.52

    /// Vertical spacing between page sections.
    public static let sectionSpacing: CGFloat = 28.0
    public static let previewHeight: CGFloat = 340.0
}
