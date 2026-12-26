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
            pageTitle: "自定义桌面 Top Shelf",
            pageSubtitle: "顶部可选全屏切换 / 卡片切换 / 分栏切换，下方多选卡片即可组成轮播并自动生效",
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
        .background(rogBackdrop.ignoresSafeArea())
        .onAppear {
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

    private var rogBackdrop: some View {
        ZStack(alignment: .topLeading) {
            selectedThemePreset.swiftUIBackground
            RadialGradient(
                colors: [selectedThemePreset.swiftUIAccentGlow, selectedThemePreset.swiftUITransparent],
                center: UnitPoint(x: 0.14, y: 0.04),
                startRadius: 20,
                endRadius: 680
            )
            RadialGradient(
                colors: [selectedThemePreset.swiftUIAccentGlow.opacity(0.6), selectedThemePreset.swiftUITransparent],
                center: UnitPoint(x: 0.92, y: 0.18),
                startRadius: 10,
                endRadius: 540
            )
            GeometryReader { geo in
                Path { path in
                    for idx in 0..<4 {
                        let startX = geo.size.width - 420 + CGFloat(idx) * 34
                        path.move(to: CGPoint(x: startX, y: 0))
                        path.addLine(to: CGPoint(x: startX + 260, y: 260))
                    }
                    path.move(to: CGPoint(x: 80, y: 186))
                    path.addLine(to: CGPoint(x: geo.size.width - 80, y: 186))
                }
                .stroke(selectedThemePreset.swiftUIGridLine, lineWidth: 1.5)
            }
        }
    }

    private var headerSection: some View {
        HStack(alignment: .center, spacing: 20) {
            RoundedRectangle(cornerRadius: 2)
                .fill(selectedThemePreset.swiftUIAccent)
                .frame(width: 6, height: 84)
                .shadow(color: selectedThemePreset.swiftUIAccent.opacity(0.8), radius: 12)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 14) {
                    Text("糖葫芦桌面主题中心")
                        .font(.system(size: 50, weight: .heavy))
                        .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

                    Text(selectedThemePreset.editionBadge)
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundColor(selectedThemePreset.swiftUIAccent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(selectedThemePreset.swiftUIAccent.opacity(0.16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(selectedThemePreset.swiftUIAccent.opacity(0.75), lineWidth: 1.2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }

                Text("两个极简配置页，点选即自动保存：支持切换桌面 App 图标与自定义电视顶部 Top Shelf（或恢复 App 默认画面）。")
                    .font(.system(size: 24, weight: .regular))
                    .foregroundColor(selectedThemePreset.swiftUISecondaryText)

                if let deepLink = incomingDeepLink, !deepLink.isEmpty {
                    Text("最近从 Top Shelf 跳转：\(deepLink)")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(selectedThemePreset.swiftUIAccent)
                }
            }
        }
    }

    private var entryCardsSection: some View {
        HStack(spacing: 48) {
            entryCardButton(
                codeTag: "MOD // 01",
                symbol: "app.badge.fill",
                title: "1. 选择 App 图标",
                subtitle: "内置 25 套多主题 3D 桌面图标，点击即自动切换",
                statusText: "当前：\(activeIconTitle)"
            ) {
                isAppIconPickerPresented = true
            }

            entryCardButton(
                codeTag: "MOD // 02",
                symbol: "sparkles.tv.fill",
                title: "2. 自定义桌面 Top Shelf",
                subtitle: "支持全屏切换、卡片切换、分栏切换三种轮播样式，以及扫码传图与视频链接轮播",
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
            return "App 默认画面"
        }
        let first = sel.selectedItems.first?.title ?? "默认推荐"
        let count = sel.selectedItems.count
        if count > 1 {
            return "\(sel.style.displayName) · \(first) 等 \(count) 项轮播"
        }
        return "\(sel.style.displayName) · \(first)"
    }

    private func entryCardButton(
        codeTag: String,
        symbol: String,
        title: String,
        subtitle: String,
        statusText: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 16) {
                    Image(systemName: symbol)
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundColor(selectedThemePreset.swiftUIAccent)
                    Text(codeTag)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(selectedThemePreset.swiftUIAccent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(selectedThemePreset.swiftUIAccent.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                    Spacer()
                    Image(systemName: "chevron.right.square.fill")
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
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(selectedThemePreset.swiftUICardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(selectedThemePreset.swiftUIAccent.opacity(0.32), lineWidth: 1.5)
            )
        }
        .buttonStyle(.card)
    }

    private var themeSelectorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("界面主题配色")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 36) {
                    ForEach(DemoThemePreset.allCases) { preset in
                        Button {
                            selectedThemePreset = preset
                        } label: {
                            HStack(spacing: 14) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(preset.swiftUIAccent)
                                    .frame(width: 18, height: 18)
                                Text(preset.title)
                                    .font(.system(size: 23, weight: .bold))
                                    .foregroundColor(preset.swiftUIPrimaryText)
                                if selectedThemePreset == preset {
                                    Image(systemName: "checkmark.square.fill")
                                        .foregroundColor(preset.swiftUIAccent)
                                }
                            }
                            .padding(.horizontal, 28)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(preset.swiftUICardBackground)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(preset.swiftUIAccent.opacity(selectedThemePreset == preset ? 0.85 : 0.25), lineWidth: 1.5)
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
        let shortVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.1"
        let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "-"
        return Text("当前版本：v\(shortVersion) (\(buildNumber))")
            .font(.system(size: 20, weight: .medium))
            .foregroundColor(selectedThemePreset.swiftUISecondaryText)
    }
}
