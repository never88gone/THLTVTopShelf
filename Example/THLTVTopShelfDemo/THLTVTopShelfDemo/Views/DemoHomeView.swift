import SwiftUI
import THLTVTopShelf

/// Home screen for the tvOS Demo App presenting two clear, focused entry points:
/// 1) App Icon picker (auto-applies & saves on tap)
/// 2) Top Shelf picker (auto-saves & refreshes on tap)
struct DemoHomeView: View {
    private let appGroupIdentifier: String? = nil
    private let keychainAccessGroup = "876385K952.com.never88gone.thltopshelf.shared"
    private let urlScheme = "thltopshelf"

    @Binding var incomingDeepLink: String?
    @State private var selectedThemePreset: DemoThemePreset = .darkDefault
    @State private var isAppIconPickerPresented = ProcessInfo.processInfo.arguments.contains("--open-appicon")
    @State private var isTopShelfPickerPresented = ProcessInfo.processInfo.arguments.contains("--open-topshelf")
    @State private var activeSelection: THLTVTopShelfSelection?
    @State private var activeIconTitle: String = "流光玻璃（默认）"

    private var iconOptions: [THLTVAppIconOption] {
        THLTVAppIconBuiltInCatalog.builtInDemoOptions()
    }

    private var requestedInitialTab: THLTVTopShelfTab? {
        for arg in ProcessInfo.processInfo.arguments {
            if arg.hasPrefix("--topshelf-tab=") {
                let raw = String(arg.dropFirst("--topshelf-tab=".count))
                switch raw {
                case "carousel": return .carousel
                case "inset": return .inset
                case "sectioned": return .sectioned
                case "upload": return .upload
                case "appOriginal": return .appOriginal
                default: break
                }
            }
        }
        return nil
    }

    private var pickerConfiguration: THLTVTopShelfConfiguration {
        THLTVTopShelfConfiguration(
            appGroupIdentifier: appGroupIdentifier,
            keychainAccessGroup: keychainAccessGroup,
            appDisplayName: "糖葫芦TopShelf",
            urlScheme: urlScheme,
            pageTitle: "配置 Top Shelf 展示",
            pageSubtitle: "顶部切换全屏轮播 / 横幅 / 卡片 / 上传图片视频，多选卡片即可组成轮播并自动生效",
            appIconPageTitle: "选择 App 图标",
            appIconPageSubtitle: "点击任意图标即可立即更换并保存桌面应用图标",
            defaultSectionTitle: "糖葫芦精选",
            defaultStyle: .carousel,
            initialTab: requestedInitialTab,
            theme: selectedThemePreset.theme,
            originalTopShelfPreviewImageName: "OriginalTopShelfPreview",
            includeBuiltInPresets: true,
            appIconOptions: iconOptions,
            onSelectionSaved: { saved in
                activeSelection = saved
            },
            onAppIconChanged: { icon in
                activeIconTitle = icon.title
            }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 40) {
                headerSection
                entryCardsSection
                themeSelectorSection
                versionFooter
            }
            .padding(.horizontal, 80)
            .padding(.vertical, 56)
        }
        .background(selectedThemePreset.swiftUIBackground.ignoresSafeArea())
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("--carousel-mode=pure") {
                let storage = THLTVTopShelfStorage(
                    appGroupIdentifier: appGroupIdentifier,
                    keychainAccessGroup: keychainAccessGroup
                )
                if var existing = storage.loadSelection() {
                    existing.style = .carousel
                    existing.carouselMode = .pure
                    existing.entryConfig.enabled = false
                    storage.saveSelection(existing, theme: selectedThemePreset.theme, notifySystem: true)
                }
            }
            activeSelection = THLTVTopShelfManager.currentSelection(
                appGroupIdentifier: appGroupIdentifier,
                keychainAccessGroup: keychainAccessGroup
            )
            let currentAlt = UIApplication.shared.alternateIconName
            if let matched = iconOptions.first(where: { $0.alternateIconName == currentAlt }) {
                activeIconTitle = matched.title
            }
        }
        .thlTVAppIconPicker(
            isPresented: $isAppIconPickerPresented,
            configuration: pickerConfiguration
        )
        .thlTVTopShelfPicker(
            isPresented: $isTopShelfPickerPresented,
            configuration: pickerConfiguration
        )
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("THLTVTopShelf 演示中心")
                .font(.system(size: 52, weight: .heavy))
                .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

            Text("两个极简配置页，点选即自动保存：支持切换桌面 App 图标与 19 套糖葫芦 Top Shelf 图库（含 App 原版）。")
                .font(.system(size: 25, weight: .regular))
                .foregroundColor(selectedThemePreset.swiftUISecondaryText)

            if let deepLink = incomingDeepLink, !deepLink.isEmpty {
                Text("最近从 Top Shelf 跳转：\(deepLink)")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(selectedThemePreset.swiftUIAccent)
            }
        }
    }

    private var entryCardsSection: some View {
        HStack(spacing: 48) {
            entryCardButton(
                symbol: "app.badge.fill",
                title: "1. 选择 App 图标",
                subtitle: "内置 19 套 3D 分层桌面图标，点击即自动切换",
                statusText: "当前：\(activeIconTitle)"
            ) {
                isAppIconPickerPresented = true
            }

            entryCardButton(
                symbol: "sparkles.tv.fill",
                title: "2. 配置 Top Shelf 展示",
                subtitle: "支持顶部标签切换样式、多图/视频轮播、扫码上传与入口配置",
                statusText: "当前：\(currentTopShelfSummary)"
            ) {
                isTopShelfPickerPresented = true
            }
        }
        .padding(.vertical, 24)
    }

    private var currentTopShelfSummary: String {
        guard let sel = activeSelection else {
            return "默认内置（糖葫芦流光玻璃）"
        }
        if sel.style == .appOriginal {
            return "App 原版 Top Shelf"
        }
        let first = sel.selectedItems.first?.title ?? "默认推荐"
        let count = sel.selectedItems.count
        if count > 1 {
            return "\(sel.style.displayName) · \(first) 等 \(count) 项轮播"
        }
        return "\(sel.style.displayName) · \(first)"
    }

    private func entryCardButton(
        symbol: String,
        title: String,
        subtitle: String,
        statusText: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    Image(systemName: symbol)
                        .font(.system(size: 38, weight: .semibold))
                        .foregroundColor(selectedThemePreset.swiftUIAccent)
                    Spacer()
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(selectedThemePreset.swiftUISecondaryText)
                }

                Text(title)
                    .font(.system(size: 34, weight: .heavy))
                    .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

                Text(subtitle)
                    .font(.system(size: 21, weight: .regular))
                    .foregroundColor(selectedThemePreset.swiftUISecondaryText)
                    .lineLimit(2)

                Text(statusText)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundColor(selectedThemePreset.swiftUIAccent)
                    .padding(.top, 4)
            }
            .padding(34)
            .frame(maxWidth: .infinity, minHeight: 256, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(selectedThemePreset.swiftUICardBackground)
            )
        }
        .buttonStyle(.card)
    }

    private var themeSelectorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("外部传入主题色测试（保持与主 App 一致）")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 36) {
                    ForEach(DemoThemePreset.allCases) { preset in
                        Button {
                            selectedThemePreset = preset
                        } label: {
                            HStack(spacing: 14) {
                                Circle()
                                    .fill(preset.swiftUIAccent)
                                    .frame(width: 22, height: 22)
                                Text(preset.title)
                                    .font(.system(size: 23, weight: .bold))
                                    .foregroundColor(preset.swiftUIPrimaryText)
                                if selectedThemePreset == preset {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(preset.swiftUIAccent)
                                }
                            }
                            .padding(.horizontal, 28)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(preset.swiftUICardBackground)
                            )
                        }
                        .buttonStyle(.card)
                    }
                }
                .padding(.horizontal, 36)
                .padding(.vertical, 28)
            }
        }
    }

    private var versionFooter: some View {
        let shortVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "-"
        return Text("当前版本：v\(shortVersion) (\(buildNumber))  ·  TestFlight 公开测试版")
            .font(.system(size: 20, weight: .medium))
            .foregroundColor(selectedThemePreset.swiftUISecondaryText)
    }
}
