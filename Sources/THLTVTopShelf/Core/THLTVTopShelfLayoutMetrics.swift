import UIKit

/// Centralized layout constants ensuring generous tvOS focus safe insets around every card list
/// so focused and scaled cards are never clipped by parent containers.
public final class THLTVTopShelfLayoutMetrics {
    /// Page horizontal safe margins for tvOS overscan compliance.
    public static let pageHorizontalInset: CGFloat = 80.0
    public static let pageTopInset: CGFloat = 42.0
    public static let pageBottomInset: CGFloat = 72.0

    /// Required top, left, bottom, right safe insets for every focusable card list.
    /// Guarantees focus zoom and drop shadow never clip against parent bounds.
    public static let cardListEdgeInsets = UIEdgeInsets(
        top: 40.0,
        left: 80.0,
        bottom: 44.0,
        right: 80.0
    )

    /// Required safe insets for compact pill/chip carousels.
    public static let pillListEdgeInsets = UIEdgeInsets(
        top: 24.0,
        left: 80.0,
        bottom: 24.0,
        right: 80.0
    )

    /// Spacing between adjacent cards inside horizontal lists.
    public static let cardInterItemSpacing: CGFloat = 40.0
    public static let pillInterItemSpacing: CGFloat = 24.0

    /// Standard card sizes.
    public static let presetCardSize = CGSize(width: 404.0, height: 152.0)
    public static let stylePillSize = CGSize(width: 196.0, height: 60.0)
    public static let shapePillSize = CGSize(width: 186.0, height: 60.0)
    public static let categoryPillSize = CGSize(width: 188.0, height: 56.0)

    /// Required safe insets for dual-column compact pill carousels.
    public static let dualColumnPillInsets = UIEdgeInsets(
        top: 20.0,
        left: 20.0,
        bottom: 20.0,
        right: 20.0
    )

    /// Item card dimensions tailored to each Top Shelf aspect ratio.
    /// Wide HDTV size preserves bundled 2320x720 banners cleanly without excessive cropping.
    public static func itemCardSize(for shape: THLTVTopShelfImageShape) -> CGSize {
        switch shape {
        case .hdtv:
            return CGSize(width: 496.0, height: 284.0)
        case .poster:
            return CGSize(width: 256.0, height: 396.0)
        case .square:
            return CGSize(width: 300.0, height: 350.0)
        }
    }

    /// Focus animation scale and elevation shadow metrics.
    public static let cardFocusedScale: CGFloat = 1.07
    public static let pillFocusedScale: CGFloat = 1.08
    public static let buttonFocusedScale: CGFloat = 1.06
    public static let cardCornerRadius: CGFloat = 22.0
    public static let focusedBorderWidth: CGFloat = 4.0
    public static let normalBorderWidth: CGFloat = 1.5
    public static let focusedShadowRadius: CGFloat = 26.0
    public static let focusedShadowOffset = CGSize(width: 0.0, height: 16.0)
    public static let focusedShadowOpacity: Float = 0.55

    /// Vertical spacing between page sections.
    public static let sectionSpacing: CGFloat = 14.0
    public static let previewHeight: CGFloat = 304.0
}
