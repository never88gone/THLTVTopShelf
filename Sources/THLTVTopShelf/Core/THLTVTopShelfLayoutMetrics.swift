import UIKit

/// Centralized layout constants ensuring generous tvOS focus safe insets around every card list
/// so focused and scaled cards are never clipped by parent containers.
public final class THLTVTopShelfLayoutMetrics {
    /// Page horizontal and vertical safe margins for tvOS overscan compliance.
    public static let pageHorizontalInset: CGFloat = 80.0
    public static let pageTopInset: CGFloat = 44.0
    public static let pageBottomInset: CGFloat = 64.0

    /// Required top, left, bottom, right safe insets for every focusable card list or grid.
    /// Guarantees focus zoom and drop shadow never clip against parent bounds.
    public static let cardListEdgeInsets = UIEdgeInsets(
        top: 40.0,
        left: 80.0,
        bottom: 48.0,
        right: 80.0
    )

    /// Compact safe insets for nested card grids such as the uploaded media grid.
    public static let nestedGridEdgeInsets = UIEdgeInsets(
        top: 32.0,
        left: 40.0,
        bottom: 40.0,
        right: 40.0
    )

    /// Safe padding for horizontal top tab and sub-control bars.
    public static let topBarRowInsets = UIEdgeInsets(
        top: 12.0,
        left: 80.0,
        bottom: 12.0,
        right: 80.0
    )

    /// Spacing between cards inside grid and carousel collections.
    public static let cardInterItemSpacing: CGFloat = 40.0
    public static let cardLineSpacing: CGFloat = 44.0
    public static let topBarChipSpacing: CGFloat = 20.0

    /// Card sizes for the two focused pickers.
    public static let topShelfGridCardSize = CGSize(width: 556.0, height: 258.0)
    public static let uploadedGridCardSize = CGSize(width: 472.0, height: 244.0)
    public static let appIconGridCardSize = CGSize(width: 416.0, height: 336.0)

    /// Retained legacy metrics for compatibility.
    public static let presetCardSize = CGSize(width: 404.0, height: 152.0)
    public static let stylePillSize = CGSize(width: 196.0, height: 60.0)
    public static let shapePillSize = CGSize(width: 186.0, height: 60.0)
    public static let categoryPillSize = CGSize(width: 188.0, height: 56.0)
    public static let pillListEdgeInsets = UIEdgeInsets(
        top: 24.0,
        left: 80.0,
        bottom: 24.0,
        right: 80.0
    )
    public static let pillInterItemSpacing: CGFloat = 24.0

    /// Item card dimensions tailored to each Top Shelf aspect ratio.
    public static func itemCardSize(for shape: THLTVTopShelfImageShape) -> CGSize {
        switch shape {
        case .hdtv:
            return CGSize(width: 556.0, height: 294.0)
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
    public static let cardCornerRadius: CGFloat = 24.0
    public static let focusedBorderWidth: CGFloat = 4.0
    public static let normalBorderWidth: CGFloat = 1.5
    public static let focusedShadowRadius: CGFloat = 28.0
    public static let focusedShadowOffset = CGSize(width: 0.0, height: 18.0)
    public static let focusedShadowOpacity: Float = 0.56
}
