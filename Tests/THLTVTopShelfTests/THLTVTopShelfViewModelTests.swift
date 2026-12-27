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
        for item in storage.mediaStore.loadUploadedItems() {
            storage.mediaStore.deleteUploadedItem(id: item.id)
        }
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

    func testMultiItemCarouselSelectionAndTabSwitching() {
        let config = THLTVTopShelfConfiguration(storageKey: storageKey)
        let viewModel = THLTVTopShelfPickerViewModel(configuration: config)
        guard viewModel.availableItems.count >= 3 else {
            XCTFail("Expected at least 3 built-in items")
            return
        }

        viewModel.switchTab(.carousel)
        let second = viewModel.availableItems[1]
        let third = viewModel.availableItems[2]

        viewModel.toggleItemInCarouselOrSelection(second)
        let multiSaved = viewModel.toggleItemInCarouselOrSelection(third)
        XCTAssertEqual(multiSaved.selectedItems.count, 3)
        XCTAssertEqual(viewModel.selectionOrder(for: second.id), 2)
        XCTAssertEqual(viewModel.selectionOrder(for: third.id), 3)

        viewModel.updateCarouselMode(.actions)
        XCTAssertEqual(viewModel.carouselMode, .actions)
        XCTAssertTrue(viewModel.entryConfig.enabled)

        viewModel.switchTab(.sectioned)
        viewModel.updateImageShape(.poster)
        XCTAssertEqual(viewModel.selectedStyle, .sectioned)
        XCTAssertEqual(viewModel.selectedImageShape, .poster)
        XCTAssertFalse(viewModel.sectionGroupingEnabled)
        let toggled = viewModel.toggleSectionGrouping()
        XCTAssertTrue(toggled.sectionGroupingEnabled)
        let restored = viewModel.toggleSectionGrouping()
        XCTAssertFalse(restored.sectionGroupingEnabled)

        let preview = THLTVTopShelfCarouselPreviewView(theme: .darkDefault)
        preview.frame = CGRect(x: 0, y: 0, width: 1920, height: 184)
        let loopVideoItem = viewModel.availableItems.first(where: { $0.id == "builtin.dyn.koi_pond" }) ?? second
        for previewStyle in [THLTVTopShelfStyle.carousel, .inset, .sectioned] {
            preview.updatePreview(
                style: previewStyle,
                carouselMode: .actions,
                imageShape: .poster,
                sectionTitle: "精选",
                sectionGroupingEnabled: true,
                entryConfig: THLTVTopShelfEntryConfig(enabled: true),
                items: [loopVideoItem, second, third],
                localImageResolver: { _ in nil },
                videoURLResolver: { item in
                    viewModel.storage.resolvedVideoURL(for: item, preferExtensionLoopback: false)
                }
            )
            preview.layoutIfNeeded()
            preview.advanceNext(animated: false)
        }

        let trimmed = viewModel.keepOnlyFirstSelected()
        XCTAssertEqual(trimmed.selectedItems.count, 1)

        let sampleSelection = viewModel.addBundledSampleVideoCarousel()
        XCTAssertEqual(sampleSelection.style, .carousel)
        XCTAssertTrue(sampleSelection.selectedItems.contains { $0.bundledVideoName == "ts_sample_video.mp4" })
        let builder = THLTVTopShelfContentBuilder(storageKey: storageKey)
        XCTAssertNotNil(builder.buildContent(from: sampleSelection))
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

    func testMultipartParserAndQRCodeGenerator() {
        let boundary = "----THLBoundary123"
        let multipart = [
            "--\(boundary)",
            "Content-Disposition: form-data; name=\"title\"",
            "",
            "测试图片标题",
            "--\(boundary)",
            "Content-Disposition: form-data; name=\"file\"; filename=\"banner.jpg\"",
            "Content-Type: image/jpeg",
            "",
            "BINARYDATA",
            "--\(boundary)--",
            ""
        ].joined(separator: "\r\n")

        let body = Data(multipart.utf8)
        let parsed = THLTVTopShelfMultipartParser.parse(body: body, boundary: boundary)
        XCTAssertEqual(parsed?.fields["title"], "测试图片标题")
        XCTAssertEqual(parsed?.fileName, "banner.jpg")
        if let range = parsed?.fileDataRange {
            XCTAssertEqual(String(data: body[range], encoding: .utf8), "BINARYDATA")
        } else {
            XCTFail("Expected parsed fileDataRange")
        }

        let qr = THLTVTopShelfQRCodeGenerator.makeImage(
            for: "http://192.168.1.10:48292",
            size: 200,
            theme: .darkDefault
        )
        XCTAssertNotNil(qr)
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

    @MainActor
    func testUploadServerEndToEndAndRenderTabSnapshots() async throws {
        let storage = THLTVTopShelfStorage(appGroupIdentifier: nil, storageKey: storageKey)
        let server = THLTVTopShelfUploadServer(appName: "DemoTV", supportsLocalFiles: false)
        var uploadedItem: THLTVTopShelfItem?
        server.onImageUploaded = { data, fileName, title in
            let saved = storage.mediaStore.saveUploadedImage(data: data, title: title, originalFileName: fileName)
            uploadedItem = saved
            return saved
        }
        server.start()
        defer { server.stop() }
        XCTAssertGreaterThan(server.port, 0)

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 640, height: 360))
        let testImage = renderer.image { ctx in
            THLTVTopShelfTheme.darkDefault.accentColor.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 640, height: 360))
        }
        let jpegData = try XCTUnwrap(testImage.jpegData(compressionQuality: 0.8))

        let boundary = "----UploadTestBoundary"
        var body = Data()
        body.append(Data("--\(boundary)\r\nContent-Disposition: form-data; name=\"title\"\r\n\r\n测试上传封面\r\n".utf8))
        body.append(Data("--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"upload_test.jpg\"\r\nContent-Type: image/jpeg\r\n\r\n".utf8))
        body.append(jpegData)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))

        var req = URLRequest(url: URL(string: "http://127.0.0.1:\(server.port)/upload/image")!)
        req.httpMethod = "POST"
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        req.httpBody = body

        let (_, resp) = try await URLSession.shared.data(for: req)
        XCTAssertEqual((resp as? HTTPURLResponse)?.statusCode, 200)
        try await Task.sleep(nanoseconds: 250_000_000)

        var videoReq = URLRequest(url: URL(string: "http://127.0.0.1:\(server.port)/upload/video")!)
        videoReq.httpMethod = "POST"
        videoReq.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        videoReq.httpBody = body
        let (_, videoResp) = try await URLSession.shared.data(for: videoReq)
        XCTAssertEqual((videoResp as? HTTPURLResponse)?.statusCode, 410)

        let htmlResp = try await URLSession.shared.data(from: URL(string: "http://127.0.0.1:\(server.port)/")!)
        let htmlText = String(data: htmlResp.0, encoding: .utf8) ?? ""
        XCTAssertFalse(htmlText.contains("/upload/video"))

        let saved = try XCTUnwrap(uploadedItem)
        XCTAssertEqual(saved.title, "测试上传封面")
        XCTAssertNotNil(saved.cachedImageFileName)

        // Snapshot 1920x1080 of entry config modal and upload tab view
        let entryVC = THLTVTopShelfEntryConfigViewController(
            entryConfig: THLTVTopShelfEntryConfig(enabled: true, customTitle: "自定义卡片标题", customSubtitle: "测试简介", customBadge: "热播"),
            sectionTitle: "糖葫芦精选",
            carouselMode: .actions,
            theme: .darkDefault
        )
        entryVC.view.frame = CGRect(x: 0, y: 0, width: 1920, height: 1080)
        entryVC.view.layoutIfNeeded()
        let entryImg = UIGraphicsImageRenderer(size: CGSize(width: 1920, height: 1080)).image { ctx in
            entryVC.view.layer.render(in: ctx.cgContext)
        }
        XCTAssertNotNil(entryImg.pngData())

        let uploadView = THLTVTopShelfUploadPanelView(theme: .darkDefault)
        uploadView.frame = CGRect(x: 0, y: 0, width: 1920, height: 820)
        uploadView.updateContent(
            serverURL: "http://192.168.1.88:48292",
            hasAppGroupContainer: false,
            items: [saved],
            selectedOrderMap: [saved.id: 1],
            localImageResolver: { item in
                item.cachedImageFileName.flatMap { storage.mediaStore.fileURL(for: $0) }
            }
        )
        uploadView.layoutIfNeeded()
        let uploadImg = UIGraphicsImageRenderer(size: CGSize(width: 1920, height: 820)).image { ctx in
            THLTVTopShelfTheme.darkDefault.backgroundColor.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 1920, height: 820))
            uploadView.layer.render(in: ctx.cgContext)
        }
        XCTAssertNotNil(uploadImg.pngData())
    }
}
