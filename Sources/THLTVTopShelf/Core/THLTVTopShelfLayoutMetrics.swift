import UIKit

/// Centralized layout constants ensuring generous tvOS focus safe insets around every card list
/// so focused and scaled cards are never clipped by parent containers.
public final class THLTVTopShelfLayoutMetrics {
    /// Page horizontal and vertical safe margins for tvOS overscan compliance.
    public static let pageHorizontalInset: CGFloat = 60.0
    public static let pageTopInset: CGFloat = 24.0
    public static let pageBottomInset: CGFloat = 40.0

    /// Required top, left, bottom, right safe insets for every focusable card list or grid.
    /// Guarantees focus zoom and drop shadow never clip against parent bounds.
    public static let cardListEdgeInsets = UIEdgeInsets(
        top: 32.0,
        left: 60.0,
        bottom: 34.0,
        right: 60.0
    )

    /// Compact safe insets for nested card grids such as the uploaded media grid.
    public static let nestedGridEdgeInsets = UIEdgeInsets(
        top: 22.0,
        left: 28.0,
        bottom: 30.0,
        right: 28.0
    )

    /// Safe padding for horizontal top tab and sub-control bars.
    public static let topBarRowInsets = UIEdgeInsets(
        top: 6.0,
        left: 60.0,
        bottom: 6.0,
        right: 60.0
    )

    /// Spacing between cards inside grid and carousel collections.
    public static let cardInterItemSpacing: CGFloat = 26.0
    public static let cardLineSpacing: CGFloat = 26.0
    public static let topBarChipSpacing: CGFloat = 14.0

    /// Card sizes for the two focused pickers (pure visual + index badge, 4-5 columns compact).
    public static let topShelfGridCardSize = CGSize(width: 430.0, height: 186.0)
    public static let uploadedGridCardSize = CGSize(width: 368.0, height: 204.0)
    public static let appIconGridCardSize = CGSize(width: 338.0, height: 210.0)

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
            return CGSize(width: 430.0, height: 240.0)
        case .poster:
            return CGSize(width: 236.0, height: 346.0)
        case .square:
            return CGSize(width: 280.0, height: 280.0)
        }
    }

    /// Focus animation scale and elevation shadow metrics.
    public static let cardFocusedScale: CGFloat = 1.06
    public static let pillFocusedScale: CGFloat = 1.06
    public static let buttonFocusedScale: CGFloat = 1.05
    public static let cardCornerRadius: CGFloat = 20.0
    public static let focusedBorderWidth: CGFloat = 4.0
    public static let normalBorderWidth: CGFloat = 1.5
    public static let focusedShadowRadius: CGFloat = 22.0
    public static let focusedShadowOffset = CGSize(width: 0.0, height: 14.0)
    public static let focusedShadowOpacity: Float = 0.56
}
