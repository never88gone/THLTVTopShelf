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

    func testSelectItemAndSavePersistsImmediately() {
        let config = THLTVTopShelfConfiguration(
            storageKey: storageKey,
            appDisplayName: "CineBox",
            urlScheme: "cinebox"
        )
        let viewModel = THLTVTopShelfPickerViewModel(configuration: config)

        guard let target = viewModel.availableItems.last else {
            XCTFail("Expected built-in items")
            return
        }

        let saved = viewModel.selectItemAndSave(target)
        XCTAssertFalse(viewModel.isUsingAppOriginal)
        XCTAssertEqual(viewModel.selectedItemID, target.id)
        XCTAssertTrue(viewModel.isItemSelected(target.id))
        XCTAssertEqual(saved.selectedItems.first?.id, target.id)
    }

    func testSelectAppOriginalAndSaveSwitchesMode() {
        let config = THLTVTopShelfConfiguration(storageKey: storageKey)
        let viewModel = THLTVTopShelfPickerViewModel(configuration: config)

        let saved = viewModel.selectAppOriginalAndSave()
        XCTAssertTrue(viewModel.isUsingAppOriginal)
        XCTAssertNil(viewModel.selectedItemID)
        XCTAssertEqual(saved.style, .appOriginal)

        if let first = viewModel.availableItems.first {
            let nextSaved = viewModel.selectItemAndSave(first)
            XCTAssertFalse(viewModel.isUsingAppOriginal)
            XCTAssertEqual(nextSaved.selectedItems.first?.id, first.id)
        }
    }

    func testAppIconViewModelInitializesDefaultOption() {
        let options = [
            THLTVAppIconOption(id: "default", title: "默认图标", alternateIconName: nil),
            THLTVAppIconOption(id: "alt1", title: "翡翠图标", alternateIconName: "AppIconEmerald")
        ]
        let config = THLTVTopShelfConfiguration(
            storageKey: storageKey,
            appIconOptions: options
        )
        let iconVM = THLTVAppIconPickerViewModel(configuration: config)
        XCTAssertEqual(iconVM.iconOptions.count, 2)
        XCTAssertEqual(iconVM.selectedIconID, "default")
    }
}
