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
                selectedItems: items,
                carouselMode: .pure
            )
        )
        XCTAssertTrue(carousel is TVTopShelfCarouselContent)
        if let carouselContent = carousel as? TVTopShelfCarouselContent {
            XCTAssertEqual(carouselContent.items.count, 3)
            XCTAssertNil(carouselContent.items.first?.displayAction)
        }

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

    func testCarouselEntryConfigAndVideoPreviewURL() {
        let storageKey = "com.thl.tvtopshelf.builder.video.\(UUID().uuidString)"
        let builder = THLTVTopShelfContentBuilder(
            appGroupIdentifier: nil,
            storageKey: storageKey,
            appDisplayName: "MyTV",
            urlScheme: "mytv",
            theme: .darkDefault
        )
        let videoItem = THLTVTopShelfItem(
            id: "uploaded.rvid.1",
            title: "测试视频",
            subtitle: "片花副标题",
            mediaKind: .video,
            imageURLString: "https://example.com/poster.jpg",
            videoURLString: "https://example.com/preview.mp4",
            isBuiltIn: false
        )
        let entry = THLTVTopShelfEntryConfig(
            enabled: true,
            customTitle: "自定义卡片标题",
            customSubtitle: "自定义简介",
            customBadge: "独家",
            deepLinkPath: "movie/99",
            playActionPath: "play/99"
        )
        let selection = THLTVTopShelfSelection(
            style: .carousel,
            imageShape: .hdtv,
            sectionTitle: "视界",
            selectedItemIDs: [videoItem.id],
            selectedItems: [videoItem],
            carouselMode: .details,
            entryConfig: entry
        )

        let content = builder.buildContent(from: selection) as? TVTopShelfCarouselContent
        XCTAssertNotNil(content)
        XCTAssertEqual(content?.style, .details)
        let first = content?.items.first
        XCTAssertEqual(first?.title, "自定义卡片标题")
        XCTAssertEqual(first?.summary, "自定义简介")
        XCTAssertEqual(first?.contextTitle, "独家")
        XCTAssertEqual(first?.previewVideoURL?.absoluteString, "https://example.com/preview.mp4")
        XCTAssertEqual(first?.displayAction?.url.absoluteString, "mytv://movie/99")
        XCTAssertEqual(first?.playAction?.url.absoluteString, "mytv://play/99")
    }

    func testExtensionMediaServerSupports200AndByteRange206() async throws {
        let payload = Data("0123456789ABCDEF".utf8)
        guard let url = THLTVTopShelfExtensionMediaServer.shared.registerMedia(
            data: payload,
            fileName: "unit_test_clip.mp4",
            contentType: "video/mp4"
        ) else {
            XCTFail("Expected valid loopback media URL")
            return
        }

        let (fullData, fullResp) = try await URLSession.shared.data(from: url)
        XCTAssertEqual((fullResp as? HTTPURLResponse)?.statusCode, 200)
        XCTAssertEqual(fullData, payload)

        var rangeReq = URLRequest(url: url)
        rangeReq.setValue("bytes=4-9", forHTTPHeaderField: "Range")
        let (rangeData, rangeResp) = try await URLSession.shared.data(for: rangeReq)
        XCTAssertEqual((rangeResp as? HTTPURLResponse)?.statusCode, 206)
        XCTAssertEqual(String(data: rangeData, encoding: .utf8), "456789")
    }

    func testLiveClockThemesAndClockVideoContent() {
        let storageKey = "com.thl.tvtopshelf.clock.\(UUID().uuidString)"
        let catalog = THLTVTopShelfBuiltInCatalog()
        let items = catalog.allBuiltInItems(appDisplayName: "MyTV", urlScheme: "mytv")
        let clockItems = items.filter { $0.artworkStyle?.isClockTheme == true }
        XCTAssertEqual(clockItems.count, 4)

        let builder = THLTVTopShelfContentBuilder(
            appGroupIdentifier: nil,
            storageKey: storageKey,
            appDisplayName: "MyTV",
            urlScheme: "mytv",
            theme: .darkDefault
        )
        let selection = THLTVTopShelfSelection(
            style: .carousel,
            imageShape: .hdtv,
            sectionTitle: "实时时钟",
            selectedItemIDs: clockItems.map(\.id),
            selectedItems: clockItems,
            carouselMode: .pure
        )
        let content = builder.buildContent(from: selection) as? TVTopShelfCarouselContent
        XCTAssertEqual(content?.items.count, 4)
        for cItem in content?.items ?? [] {
            let urlStr = cItem.imageURL(for: .screenScale2x)?.absoluteString ?? ""
            XCTAssertTrue(urlStr.hasPrefix("data:image/jpeg;base64,"), "Expected dynamic JPEG data URL for clock item")
        }

        if let videoClock = items.first(where: { $0.id == "builtin.clock.video" }) {
            let vSelection = THLTVTopShelfSelection(
                style: .carousel,
                imageShape: .hdtv,
                sectionTitle: "动态时钟",
                selectedItemIDs: [videoClock.id],
                selectedItems: [videoClock],
                carouselMode: .pure
            )
            let vContent = builder.buildContent(from: vSelection) as? TVTopShelfCarouselContent
            XCTAssertTrue(vContent?.items.first?.previewVideoURL?.absoluteString.hasSuffix("ts_clock_video.mp4") == true)
        } else {
            XCTFail("Expected builtin.clock.video item")
        }

        let demoIcons = THLTVAppIconBuiltInCatalog.builtInDemoOptions()
        XCTAssertEqual(demoIcons.count, 45)
        for icon in demoIcons {
            if let bundled = icon.bundledPreviewImageName {
                XCTAssertNotNil(THLTVTopShelfResourceBundle.shared.image(named: bundled), "Missing preview image \(bundled)")
            }
        }

        let loopVideoIDs = [
            "builtin.dyn.koi_pond",
            "builtin.dyn.abyssal_fish",
            "builtin.dyn.arctic_aurora",
            "builtin.dyn.sakura_breeze",
            "builtin.dyn.autumn_shrine"
        ]
        let loopVideos = items.filter { loopVideoIDs.contains($0.id) }
        XCTAssertEqual(loopVideos.count, 5)
        for videoItem in loopVideos {
            XCTAssertEqual(videoItem.mediaKind, .video)
            if let bundledImg = videoItem.bundledImageName {
                XCTAssertNotNil(THLTVTopShelfResourceBundle.shared.image(named: bundledImg), "Missing banner cover \(bundledImg)")
                if bundledImg.hasPrefix("ts_") {
                    let fullImg = "ts_full_" + bundledImg.dropFirst(3)
                    XCTAssertNotNil(THLTVTopShelfResourceBundle.shared.image(named: fullImg), "Missing full cover \(fullImg)")
                }
            }
            if let bundledVid = videoItem.bundledVideoName {
                XCTAssertNotNil(THLTVTopShelfResourceBundle.shared.videoURL(named: bundledVid), "Missing video \(bundledVid)")
            } else {
                XCTFail("Expected bundledVideoName for \(videoItem.id)")
            }
        }

        let dynSelection = THLTVTopShelfSelection(
            style: .carousel,
            imageShape: .hdtv,
            sectionTitle: "动态壁纸",
            selectedItemIDs: loopVideos.map(\.id),
            selectedItems: loopVideos,
            carouselMode: .pure
        )
        let dynContent = builder.buildContent(from: dynSelection) as? TVTopShelfCarouselContent
        XCTAssertEqual(dynContent?.items.count, 5)
        for cItem in dynContent?.items ?? [] {
            XCTAssertTrue(cItem.previewVideoURL?.lastPathComponent.hasSuffix(".mp4") == true)
        }
    }

    func testSectionGroupingMultiColumnAndSingleMergedColumn() {
        let storageKey = "com.thl.tvtopshelf.grouping.\(UUID().uuidString)"
        let builder = THLTVTopShelfContentBuilder(storageKey: storageKey, theme: .darkDefault)

        let itemA = THLTVTopShelfItem(id: "a1", title: "A1", subtitle: "S", category: "实时时钟")
        let itemB = THLTVTopShelfItem(id: "b1", title: "B1", subtitle: "S", category: "精选主题")
        let itemC = THLTVTopShelfItem(id: "a2", title: "A2", subtitle: "S", category: "实时时钟")

        let groupedSelection = THLTVTopShelfSelection(
            style: .sectioned,
            imageShape: .hdtv,
            sectionTitle: "合并标题",
            selectedItemIDs: ["a1", "b1", "a2"],
            selectedItems: [itemA, itemB, itemC],
            sectionGroupingEnabled: true
        )
        let groupedContent = builder.buildContent(from: groupedSelection) as? TVTopShelfSectionedContent
        XCTAssertEqual(groupedContent?.sections.count, 2)
        XCTAssertEqual(groupedContent?.sections.first?.title, "实时时钟")
        XCTAssertEqual(groupedContent?.sections.first?.items.count, 2)
        XCTAssertEqual(groupedContent?.sections.last?.title, "精选主题")
        XCTAssertEqual(groupedContent?.sections.last?.items.count, 1)

        let mergedSelection = THLTVTopShelfSelection(
            style: .sectioned,
            imageShape: .hdtv,
            sectionTitle: "合并单栏",
            selectedItemIDs: ["a1", "b1", "a2"],
            selectedItems: [itemA, itemB, itemC],
            sectionGroupingEnabled: false
        )
        let mergedContent = builder.buildContent(from: mergedSelection) as? TVTopShelfSectionedContent
        XCTAssertEqual(mergedContent?.sections.count, 1)
        XCTAssertEqual(mergedContent?.sections.first?.title, "合并单栏")
        XCTAssertEqual(mergedContent?.sections.first?.items.count, 3)
    }
}
