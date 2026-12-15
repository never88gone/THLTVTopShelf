import XCTest
@testable import THLTVTopShelf

final class THLTVTopShelfLayoutMetricsTests: XCTestCase {
    func testCardListInsetsHaveFourSidedSafeSpacingForFocusZoom() {
        let insets = THLTVTopShelfLayoutMetrics.cardListEdgeInsets
        XCTAssertGreaterThanOrEqual(insets.top, 32.0)
        XCTAssertGreaterThanOrEqual(insets.bottom, 32.0)
        XCTAssertGreaterThanOrEqual(insets.left, 48.0)
        XCTAssertGreaterThanOrEqual(insets.right, 48.0)
        XCTAssertGreaterThan(THLTVTopShelfLayoutMetrics.cardInterItemSpacing, 24.0)

        let pillInsets = THLTVTopShelfLayoutMetrics.pillListEdgeInsets
        XCTAssertGreaterThanOrEqual(pillInsets.top, 20.0)
        XCTAssertGreaterThanOrEqual(pillInsets.bottom, 20.0)
        XCTAssertGreaterThanOrEqual(pillInsets.left, 48.0)
        XCTAssertGreaterThanOrEqual(pillInsets.right, 48.0)
    }
}
