import XCTest
@testable import THLTVTopShelf

final class THLTVTopShelfViewModelTests: XCTestCase {
    private var storageKey: String!

    override func setUp() {
        super.setUp()
        storageKey = "com.thl.tvtopshelf.vmtests.\(UUID().uuidString)"
    }

    override func tearDown() {
        let storage = THLTVTopShelfStorage(appGroupIdentifier: nil, storageKey: storageKey)
        storage.clearSelection(notifySystem: false)
        super.tearDown()
    }

    func testApplyPresetUpdatesStyleShapeAndItems() {
        let config = THLTVTopShelfConfiguration(
            storageKey: storageKey,
            appDisplayName: "CineBox",
            urlScheme: "cinebox"
        )
        let viewModel = THLTVTopShelfPickerViewModel(configuration: config)

        guard let carouselPreset = viewModel.presets.first(where: { $0.style == .carousel }) else {
            XCTFail("Expected built-in carousel preset")
            return
        }

        viewModel.applyPreset(carouselPreset)

        XCTAssertEqual(viewModel.selectedPresetID, carouselPreset.id)
        XCTAssertEqual(viewModel.selectedStyle, .carousel)
        XCTAssertEqual(viewModel.selectedItems.count, carouselPreset.items.count)
        XCTAssertTrue(viewModel.hasUnsavedChanges)
    }

    func testToggleItemSelectionRespectsMinAndMaxBounds() {
        let config = THLTVTopShelfConfiguration(
            storageKey: storageKey,
            maxSelectedItems: 2
        )
        let viewModel = THLTVTopShelfPickerViewModel(configuration: config)

        XCTAssertEqual(viewModel.selectedItems.count, 2)

        if let unselected = viewModel.availableItems.first(where: { item in
            !viewModel.selectedItems.contains(where: { $0.id == item.id })
        }) {
            viewModel.toggleItemSelection(unselected)
            XCTAssertEqual(viewModel.selectedItems.count, 2)
        }

        let secondItem = viewModel.selectedItems[1]
        viewModel.toggleItemSelection(secondItem)
        XCTAssertEqual(viewModel.selectedItems.count, 1)

        let lastItem = viewModel.selectedItems[0]
        viewModel.toggleItemSelection(lastItem)
        XCTAssertEqual(viewModel.selectedItems.count, 1)
    }

    func testSelectAppOriginalStyleAndRevertToItemSelection() {
        let config = THLTVTopShelfConfiguration(storageKey: storageKey)
        let viewModel = THLTVTopShelfPickerViewModel(configuration: config)

        viewModel.selectStyle(.appOriginal)
        XCTAssertEqual(viewModel.selectedStyle, .appOriginal)
        XCTAssertFalse(viewModel.selectedStyle.usesSelectedItems)

        if let firstItem = viewModel.availableItems.first {
            viewModel.toggleItemSelection(firstItem)
            XCTAssertEqual(viewModel.selectedStyle, .inset)
            XCTAssertTrue(viewModel.selectedStyle.usesSelectedItems)
        }
    }

    func testCategoryFilterNarrowsFilteredItemsWithoutLosingSelections() {
        let config = THLTVTopShelfConfiguration(storageKey: storageKey)
        let viewModel = THLTVTopShelfPickerViewModel(configuration: config)

        XCTAssertTrue(viewModel.categories.contains("全部"))
        XCTAssertEqual(viewModel.filteredItems.count, viewModel.availableItems.count)

        if let secondCategory = viewModel.categories.first(where: { $0 != "全部" }) {
            let initialSelectedCount = viewModel.selectedItems.count
            viewModel.selectCategory(secondCategory)
            XCTAssertEqual(viewModel.selectedCategory, secondCategory)
            XCTAssertTrue(viewModel.filteredItems.allSatisfy { $0.category == secondCategory })
            XCTAssertEqual(viewModel.selectedItems.count, initialSelectedCount)
        }
    }
}
