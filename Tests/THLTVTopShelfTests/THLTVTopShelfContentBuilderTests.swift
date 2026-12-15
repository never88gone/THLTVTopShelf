import XCTest
import TVServices
@testable import THLTVTopShelf

final class THLTVTopShelfContentBuilderTests: XCTestCase {
    func testBuildSectionedInsetAndCarouselContents() {
        let storageKey = "com.thl.tvtopshelf.builder.\(UUID().uuidString)"
        let builder = THLTVTopShelfContentBuilder(
            appGroupIdentifier: nil,
            storageKey: storageKey,
            appDisplayName: "MyTV",
            urlScheme: "mytv",
            theme: .midnightBlue
        )
        let catalog = THLTVTopShelfBuiltInCatalog()
        let items = Array(catalog.allBuiltInItems(appDisplayName: "MyTV", urlScheme: "mytv").prefix(3))

        let sectioned = builder.buildContent(
            from: THLTVTopShelfSelection(
                style: .sectioned,
                imageShape: .square,
                sectionTitle: "方形入口",
                selectedItemIDs: items.map(\.id),
                selectedItems: items
            )
        )
        XCTAssertTrue(sectioned is TVTopShelfSectionedContent)
        if let sectionedContent = sectioned as? TVTopShelfSectionedContent {
            XCTAssertEqual(sectionedContent.sections.first?.title, "方形入口")
            XCTAssertEqual(sectionedContent.sections.first?.items.count, 3)
            XCTAssertEqual(sectionedContent.sections.first?.items.first?.imageShape, .square)
        }

        let inset = builder.buildContent(
            from: THLTVTopShelfSelection(
                style: .inset,
                imageShape: .hdtv,
                sectionTitle: "横幅",
                selectedItemIDs: items.map(\.id),
                selectedItems: items
            )
        )
        XCTAssertTrue(inset is TVTopShelfInsetContent)

        let carousel = builder.buildContent(
            from: THLTVTopShelfSelection(
                style: .carousel,
                imageShape: .hdtv,
                sectionTitle: "轮播",
                selectedItemIDs: items.map(\.id),
                selectedItems: items
            )
        )
        XCTAssertTrue(carousel is TVTopShelfCarouselContent)

        let appOriginal = builder.buildContent(
            from: THLTVTopShelfSelection(
                style: .appOriginal,
                imageShape: .hdtv,
                sectionTitle: "原版",
                selectedItemIDs: [],
                selectedItems: []
            )
        )
        XCTAssertNil(appOriginal)
    }
}
