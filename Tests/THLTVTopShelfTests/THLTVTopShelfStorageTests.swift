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
        for uploaded in storage.mediaStore.loadUploadedItems() {
            storage.mediaStore.deleteUploadedItem(id: uploaded.id)
        }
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
            selectedPresetID: "preset.poster_gallery",
            carouselMode: .actions,
            entryConfig: THLTVTopShelfEntryConfig(enabled: true, customTitle: "入口名称")
        )

        let saved = storage.saveSelection(selection, theme: .cinemaGold, notifySystem: false)
        let loaded = storage.loadSelection()

        XCTAssertNotNil(loaded)
        XCTAssertEqual(loaded?.style, .sectioned)
        XCTAssertEqual(loaded?.imageShape, .poster)
        XCTAssertEqual(loaded?.sectionTitle, "测试推荐")
        XCTAssertEqual(loaded?.carouselMode, .actions)
        XCTAssertEqual(loaded?.entryConfig.customTitle, "入口名称")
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

    func testMediaStoreAddRemoteAndDelete() {
        let added = storage.mediaStore.addRemoteMedia(
            kind: .video,
            mediaURLString: "https://example.com/sample.mp4",
            posterURLString: "https://example.com/sample.jpg",
            title: "测试网络视频"
        )
        XCTAssertNotNil(added)
        XCTAssertEqual(added?.mediaKind, .video)
        XCTAssertEqual(storage.mediaStore.loadUploadedItems().count, 1)
        if let added {
            XCTAssertEqual(storage.resolvedVideoURL(for: added)?.absoluteString, "https://example.com/sample.mp4")
            storage.mediaStore.deleteUploadedItem(id: added.id)
        }
        XCTAssertEqual(storage.mediaStore.loadUploadedItems().count, 0)
    }

    func testBackwardCompatibleDecoding() throws {
        let legacyJSON = """
        {
          "style": "carousel",
          "imageShape": "hdtv",
          "sectionTitle": "旧版标题",
          "selectedItemIDs": ["legacy.1"],
          "selectedItems": [
            {
              "id": "legacy.1",
              "title": "旧版卡片",
              "subtitle": "旧版说明",
              "category": "默认",
              "isBuiltIn": true
            }
          ],
          "updatedAt": 0
        }
        """
        let decoded = try JSONDecoder().decode(THLTVTopShelfSelection.self, from: Data(legacyJSON.utf8))
        XCTAssertEqual(decoded.style, .carousel)
        XCTAssertEqual(decoded.carouselMode, .pure)
        XCTAssertFalse(decoded.entryConfig.enabled)
        XCTAssertEqual(decoded.selectedItems.first?.mediaKind, .image)
    }
}
