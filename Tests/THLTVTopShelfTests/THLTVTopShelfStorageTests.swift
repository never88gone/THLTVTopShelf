import XCTest
@testable import THLTVTopShelf

final class THLTVTopShelfStorageTests: XCTestCase {
    private var storageKey: String!
    private var storage: THLTVTopShelfStorage!

    override func setUp() {
        super.setUp()
        storageKey = "com.thl.tvtopshelf.tests.\(UUID().uuidString)"
        storage = THLTVTopShelfStorage(appGroupIdentifier: nil, storageKey: storageKey)
    }

    override func tearDown() {
        storage.clearSelection(notifySystem: false)
        super.tearDown()
    }

    func testSaveAndLoadSelectionPersistsArtworkFiles() {
        let catalog = THLTVTopShelfBuiltInCatalog()
        let items = Array(catalog.allBuiltInItems(appDisplayName: "DemoTV", urlScheme: "demotv").prefix(2))
        let selection = THLTVTopShelfSelection(
            style: .sectioned,
            imageShape: .poster,
            sectionTitle: "测试推荐",
            selectedItemIDs: items.map(\.id),
            selectedItems: items,
            selectedPresetID: "preset.poster_gallery"
        )

        let saved = storage.saveSelection(selection, theme: .cinemaGold, notifySystem: false)
        let loaded = storage.loadSelection()

        XCTAssertNotNil(loaded)
        XCTAssertEqual(loaded?.style, .sectioned)
        XCTAssertEqual(loaded?.imageShape, .poster)
        XCTAssertEqual(loaded?.sectionTitle, "测试推荐")
        XCTAssertEqual(loaded?.selectedItems.count, 2)

        for item in saved.selectedItems {
            XCTAssertNotNil(item.cachedImageFileName)
            let resolvedURL = storage.resolvedImageURL(
                for: item,
                style: .sectioned,
                imageShape: .poster,
                theme: .cinemaGold
            )
            XCTAssertNotNil(resolvedURL)
        }
    }

    func testClearSelectionRemovesPersistedData() {
        let catalog = THLTVTopShelfBuiltInCatalog()
        let selection = catalog.defaultSelection()
        storage.saveSelection(selection, notifySystem: false)
        XCTAssertNotNil(storage.loadSelection())

        storage.clearSelection(notifySystem: false)
        XCTAssertNil(storage.loadSelection())
    }
}
