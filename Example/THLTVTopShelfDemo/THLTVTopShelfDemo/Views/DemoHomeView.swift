import SwiftUI
import THLTVTopShelf

/// Home screen for the tvOS Demo App allowing testers to inspect current Top Shelf state,
/// switch host-injected color themes, and launch the THLTVTopShelf picker.
struct DemoHomeView: View {
    private let keychainAccessGroup = "876385K952.com.never88gone.thltopshelf.shared"
    private let urlScheme = "thltopshelf"

    @Binding var incomingDeepLink: String?
    @State private var selectedThemePreset: DemoThemePreset = .darkDefault
    @State private var isPickerPresented = ProcessInfo.processInfo.arguments.contains("--open-picker")
    @State private var activeSelection: THLTVTopShelfSelection?

    private var pickerConfiguration: THLTVTopShelfConfiguration {
        THLTVTopShelfConfiguration(
            appGroupIdentifier: nil,
            keychainAccessGroup: keychainAccessGroup,
            appDisplayName: "糖葫芦TopShelf",
            urlScheme: urlScheme,
            pageTitle: "糖葫芦 Top Shelf 选择器",
            pageSubtitle: "已内置 21 套糖葫芦系列 Top Shelf 原图，保存后返回 Apple TV 桌面即可实时查看",
            defaultSectionTitle: "糖葫芦精选",
            theme: selectedThemePreset.theme,
            originalTopShelfPreviewImageName: "OriginalTopShelfPreview",
            includeBuiltInPresets: true,
            maxSelectedItems: 10,
            onSelectionSaved: { saved in
                activeSelection = saved
            }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 36) {
                headerSection
                currentStatusCard
                themeSelectorSection
                launchSection
            }
            .padding(.horizontal, 80)
            .padding(.vertical, 60)
        }
        .background(selectedThemePreset.swiftUIBackground.ignoresSafeArea())
        .onAppear {
            activeSelection = THLTVTopShelfManager.currentSelection(
                appGroupIdentifier: nil,
                keychainAccessGroup: keychainAccessGroup
            ) ?? THLTVTopShelfBuiltInCatalog().defaultSelection(
                appDisplayName: "糖葫芦TopShelf",
                urlScheme: urlScheme
            )
        }
        .thlTVTopShelfPicker(
            isPresented: $isPickerPresented,
            configuration: pickerConfiguration
        )
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("THLTVTopShelf 测试中心")
                .font(.system(size: 54, weight: .heavy))
                .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

            Text("内置 21 套糖葫芦全系列 Top Shelf 横幅，支持风格切换、比例定制、实时预览与外部颜色主题注入。")
                .font(.system(size: 26, weight: .regular))
                .foregroundColor(selectedThemePreset.swiftUISecondaryText)

            if let deepLink = incomingDeepLink, !deepLink.isEmpty {
                Text("最近从 Top Shelf 跳转：\(deepLink)")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(selectedThemePreset.swiftUIAccent)
                    .padding(.top, 4)
            }
        }
    }

    private var currentStatusCard: some View {
        let selection = activeSelection
        let styleName = selection?.style.displayName ?? "未保存（默认内置方案）"
        let shapeName = (selection?.style == .appOriginal)
            ? "原版自带"
            : (selection?.imageShape.displayName ?? "16:9 宽屏")
        let itemSummary = (selection?.style == .appOriginal)
            ? "App 原生"
            : "\(selection?.selectedItems.count ?? 0) 项"

        return VStack(alignment: .leading, spacing: 14) {
            Text("当前生效的 Top Shelf 配置")
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

            HStack(spacing: 40) {
                statusMetric(title: "展示风格", value: styleName)
                statusMetric(title: "卡片比例", value: shapeName)
                statusMetric(title: "已选条目", value: itemSummary)
                statusMetric(title: "当前传入主题", value: selectedThemePreset.title)
            }
        }
        .padding(34)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(selectedThemePreset.swiftUICardBackground)
        )
    }

    private var themeSelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("第一步：选择外部传入的主题风格")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 40) {
                    ForEach(DemoThemePreset.allCases) { preset in
                        Button {
                            selectedThemePreset = preset
                        } label: {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Circle()
                                        .fill(preset.swiftUIAccent)
                                        .frame(width: 24, height: 24)
                                    Text(preset.title)
                                        .font(.system(size: 26, weight: .bold))
                                        .foregroundColor(preset.swiftUIPrimaryText)
                                    Spacer()
                                    if selectedThemePreset == preset {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(preset.swiftUIAccent)
                                    }
                                }
                                Text(preset.subtitle)
                                    .font(.system(size: 20, weight: .regular))
                                    .foregroundColor(preset.swiftUISecondaryText)
                                    .lineLimit(2)
                            }
                            .padding(26)
                            .frame(width: 480, height: 156, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(preset.swiftUICardBackground)
                            )
                        }
                        .buttonStyle(.card)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 36)
            }
        }
    }

    private var launchSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("第二步：进入 Top Shelf 选择器配置桌面顶部栏")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(selectedThemePreset.swiftUIPrimaryText)

            HStack(spacing: 36) {
                Button {
                    isPickerPresented = true
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "sparkles.tv.fill")
                        Text("打开 Top Shelf 选择器")
                    }
                    .font(.system(size: 28, weight: .bold))
                    .padding(.horizontal, 36)
                    .padding(.vertical, 20)
                }

                Button {
                    THLTVTopShelfManager.notifySystemTopShelfChanged()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.clockwise.circle.fill")
                        Text("立即通知系统刷新 Top Shelf")
                    }
                    .font(.system(size: 26, weight: .semibold))
                    .padding(.horizontal, 32)
                    .padding(.vertical, 20)
                }
            }
            .padding(.vertical, 20)

            Text(versionCaption)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(selectedThemePreset.swiftUISecondaryText)
                .padding(.top, 8)
        }
    }

    private var versionCaption: String {
        let shortVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "-"
        return "当前版本：v\(shortVersion) (\(buildNumber))  ·  TestFlight 公开测试版"
    }

    private func statusMetric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(selectedThemePreset.swiftUISecondaryText)
            Text(value)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(selectedThemePreset.swiftUIAccent)
        }
    }
}
