# THLTVTopShelf

专为 **tvOS 16.0+** 打造的通用 Top Shelf 选择器、内置图库与 Top Shelf Extension 渲染组件，同时支持 **Swift Package Manager (SPM)** 与 **CocoaPods**。

---

## ⚠️ 接入前必读：集成后能自动修改什么？不能直接修改什么？

很多开发者在接入前会关心：**“我的 App 引入这个 Framework 并跳转到配置页后，点击保存就能自动修改主屏幕的 Top Shelf 和 App 桌面图标吗？”**

以下是基于 Apple tvOS 系统机制的准确说明：

| 能力 | 仅引入 Framework 后能否生效？ | 实际情况与接入前提 |
| :--- | :--- | :--- |
| **1. 动态修改桌面 Top Shelf** | **可以生效**（需 3 步极简配置） | tvOS 规定只有 App 自带的 **Top Shelf Extension**（`.appex`）才能向系统提供主屏幕 Top Shelf。<br>宿主 App **必须包含 Top Shelf Extension Target**（继承本库 `THLTVTopShelfContentProvider`），并与主 App 配置同一个 `keychain-access-groups`（**无需修改描述文件**）。配置完成后，在选择器点击「保存并应用」即可立即刷新桌面 Top Shelf。 |
| **2. 动态修改 App 桌面图标** | **不能仅靠 Framework 自动修改** | tvOS 系统（10.2+）虽然提供 `UIApplication.shared.setAlternateIconName`，但苹果强制要求：<br>① 备选图标必须是独立的 **`.imagestack`** 并直接编译进**宿主 App 自己的 `Assets.xcassets`**（Framework/Pod 资源包无法充当主 App 的 `CFBundleAlternateIcons`）；<br>② 宿主工程需开启 `Include All App Icon Assets`。<br>因此本库专注 **Top Shelf 选择与切换**；如宿主 App 自身配置了备选 `.imagestack` 图标，可在 `onSelectionSaved` 回调中顺带调用 `setAlternateIconName`（文末附完整配置方法）。 |

---

## 核心特性

- **内置 22 套真实糖葫芦系列 Top Shelf 原图**：框架已直接打包收录流光玻璃、翡翠玻璃及来自糖葫芦影音、音乐、浏览器、投屏等系列的 22 套真实 Top Shelf 高清横幅图 + 4 套矢量艺术主题，不同 App 引入即可开箱使用，同时支持注入自定义条目与远程/本地封面。
- **支持「使用 App 原版 Top Shelf」一键切换**：用户可在选择器中随时切回 **「App 原版」**（自动由系统渲染宿主 App `AppIcon.brandassets` 原生静态 Top Shelf，或回调宿主重写的 `loadOriginalTopShelfContent` 保留原动态逻辑）。
- **免改描述文件的 Keychain 跨进程同步（方案 1）**：基于 Apple 描述文件默认自带的 `<TeamID>.*` 通配符实现跨进程配置同步，老项目接入 **无需修改或重新签发 `.mobileprovision` 描述文件**，仅在 `.entitlements` 添加一行共享组即可。
- **实时所见即所得预览**：在 tvOS 选择器页面内支持实时预览 `App 原版`、`Sectioned`（卡片分组）、`Inset`（内嵌横幅）和 `Carousel`（全屏轮播）以及 `16:9` / `2:3` / `1:1` 卡片比例。
- **UIKit + SwiftUI 双接入**：UIKit 主控制器提供完整 Siri Remote 焦点体验，同时提供 `THLTVTopShelfPickerView` 与 `.thlTVTopShelfPicker(...)` SwiftUI 便捷封装。
- **外部主题颜色可配置**：全库所有颜色集中定义于 `THLTVTopShelfTheme.swift` 一个文件内，支持主 App 传入品牌主题色，保持与主 App 视觉风格完全一致。
- **tvOS 焦点防裁切布局**：所有卡片列表统一强制应用上下左右四周焦点安全留白（`THLTVTopShelfLayoutMetrics.cardListEdgeInsets`）与 `clipsToBounds = false`，卡片聚焦放大与阴影绝不会被父视图截断。

---

## 目录结构

```text
Sources/THLTVTopShelf/
├── BuiltIn/           # 内置 Top Shelf 方案库、20 套真实横幅索引与矢量海报渲染器
├── Core/              # 统一对外入口 Manager、资源 Bundle 与 tvOS 焦点安全间距常量
├── Extension/         # Top Shelf Extension 内容构建器与 Provider 基类
├── Models/            # 风格、比例、条目、方案、配置与持久化模型
├── Resources/         # 内置的 20 套高清 Top Shelf 横幅资源包
├── Storage/           # Keychain 跨进程存储、App Group 持久化与图片缓存加载器
├── SwiftUI/           # SwiftUI 兼容视图与 ViewModifier
├── Theme/             # 全库唯一颜色定义文件 THLTVTopShelfTheme.swift
├── ViewControllers/   # UIKit 主配置选择器控制器
├── ViewModels/        # 选择器状态管理与交互逻辑
└── Views/             # 顶部栏、实时预览、可聚焦卡片与横向列表容器
```

---

## 其他 tvOS App 完整集成指南（4 步接入）

### 第 1 步：引入 THLTVTopShelf（主 App + Extension 两个 Target 都需要）

#### 方式 A：Swift Package Manager (SPM)

在 Xcode 中选择 `File -> Add Package Dependencies...`，输入仓库地址：

```text
https://github.com/never88gone/THLTVTopShelf.git
```

或直接在 `Package.swift` 中添加：

```swift
dependencies: [
    .package(url: "https://github.com/never88gone/THLTVTopShelf.git", from: "1.5.0")
]
```

> ⚠️ 在 Xcode 添加依赖时，请务必将 `THLTVTopShelf` 同时勾选添加到 **主 App Target** 和 **Top Shelf Extension Target**。

#### 方式 B：CocoaPods

在 `Podfile` 中为 tvOS 主 App 和 Top Shelf Extension 同时引入：

```ruby
platform :tvos, '16.0'

target 'YourTVApp' do
  use_frameworks!
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '1.5.0'
end

target 'YourTVAppTopShelf' do
  use_frameworks!
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '1.5.0'
end
```

---

### 第 2 步：添加并配置 Top Shelf Extension（3 行代码）

如果宿主 App 还没有 Top Shelf Extension，请在 Xcode 中新建：
1. 点击 `File -> New -> Target...` -> 选择 **tvOS** -> **TV Services Extension**（例如命名为 `YourTVAppTopShelf`）；
2. 打开该 Extension 生成的 `ContentProvider.swift`，全部替换为以下内容：

```swift
import TVServices
import THLTVTopShelf

final class ContentProvider: THLTVTopShelfContentProvider {
    /// 与主 App 保持一致的 Keychain 共享组（格式：<你的TeamID>.<共享标识>）
    override var keychainAccessGroup: String? {
        "YOUR_TEAM_ID.com.yourcompany.yourtvapp.topshelf.shared"
    }

    /// 主 App 的展示名称（用于兜底标题）
    override var appDisplayName: String? {
        "我的影院"
    }

    /// 主 App 的 URL Scheme（用于点击 Top Shelf 卡片跳转回 App）
    override var urlScheme: String? {
        "yourtvapp"
    }

    // 可选：如果宿主 App 原本已有自定义的动态 Top Shelf 逻辑，可重写此方法；
    // 若不重写，当用户在选择器选中「App 原版」时，系统会自动显示主 App Assets.xcassets 中的静态 Top Shelf 图。
    // override func loadOriginalTopShelfContent(completionHandler: @escaping (TVTopShelfContent?) -> Void) {
    //     super.loadOriginalTopShelfContent(completionHandler: completionHandler)
    // }
}
```

3. 检查 Extension 的 `Info.plist`，确保包含（Xcode 新建 TV Services Extension 时会自动生成）：
   - `NSExtensionPointIdentifier` = `com.apple.tv-top-shelf`
   - `NSExtensionPrincipalClass` = `$(PRODUCT_MODULE_NAME).ContentProvider`
   - `UIRequiredDeviceCapabilities` 包含 `arm64`

---

### 第 3 步：配置共享 Keychain Access Group（免改描述文件）

Apple 签发的每一份普通描述文件都天然自带通配符 `keychain-access-groups = ["<TeamID>.*"]`，因此**无需去苹果后台勾选 App Group，也无需修改或重新下载你原有的 `.mobileprovision` 描述文件**。

只需要在 Xcode 中打开 **主 App** 和 **Top Shelf Extension** 各自的 `.entitlements` 文件（若没有则分别开启 Xcode 的 `Signing & Capabilities -> + Capability -> Keychain Sharing` 即可，不会影响原描述文件），添加同一条组名：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>keychain-access-groups</key>
    <array>
        <string>$(AppIdentifierPrefix)com.yourcompany.yourtvapp.topshelf.shared</string>
    </array>
</dict>
</plist>
```

> **重要提醒**：在代码里传入 `keychainAccessGroup` 时，请写为完整的 `"<你的TeamID>.com.yourcompany.yourtvapp.topshelf.shared"`（例如 `"876385K952.com.never88gone.thltopshelf.shared"`），确保主 App 与 Extension 两边完全一致。
> 如果宿主 App 本身已经配置好了 App Group，也可以继续通过 `appGroupIdentifier` 传入使用（两者可单独或同时启用）。

---

### 第 4 步：在主 App 中添加入口跳转到 Top Shelf 配置页

#### 方式 A：UIKit 跳转（Modal 弹出 或 Navigation Push）

```swift
import UIKit
import THLTVTopShelf

final class SettingsViewController: UIViewController {
    func openTopShelfSettings() {
        // 1. 传入与主 App 风格一致的主题颜色（全部颜色均由 THLTVTopShelfTheme 管理）
        let theme = THLTVTopShelfTheme.custom(
            accentColor: .systemOrange,
            backgroundColor: UIColor(red: 0.06, green: 0.07, blue: 0.10, alpha: 1.0)
        )
        // 也可直接使用内置主题：.darkDefault / .midnightBlue / .cinemaGold

        // 2. 构建配置
        let config = THLTVTopShelfConfiguration(
            keychainAccessGroup: "YOUR_TEAM_ID.com.yourcompany.yourtvapp.topshelf.shared",
            appDisplayName: "我的影院",
            urlScheme: "yourtvapp",
            pageTitle: "桌面 Top Shelf 设置",
            pageSubtitle: "选择风格与封面，保存后返回 Apple TV 桌面即可查看",
            theme: theme,
            // 可选：附加主 App 自己的业务条目（会与内置 22 套图一起展示，也可设 includeBuiltInPresets: false 仅用自定义）
            customItems: [
                THLTVTopShelfItem(
                    id: "custom.featured",
                    title: "本周热播推荐",
                    subtitle: "点击直达播放详情",
                    badge: "热播",
                    category: "App 推荐",
                    imageURLString: "https://example.com/poster.jpg",
                    deepLinkPath: "yourtvapp://movie/1001"
                )
            ],
            includeBuiltInPresets: true,
            maxSelectedItems: 10
        ) { savedSelection in
            print("已保存 Top Shelf 风格：\(savedSelection.style.displayName)")
        }

        // 3. 一键全屏跳转（或使用 pushPicker 推入导航栈）
        THLTVTopShelfManager.presentPicker(from: self, configuration: config)
    }
}
```

#### 方式 B：SwiftUI 跳转

```swift
import SwiftUI
import THLTVTopShelf

struct SettingsView: View {
    @State private var showTopShelfPicker = false

    private var config: THLTVTopShelfConfiguration {
        THLTVTopShelfConfiguration(
            keychainAccessGroup: "YOUR_TEAM_ID.com.yourcompany.yourtvapp.topshelf.shared",
            appDisplayName: "我的影院",
            urlScheme: "yourtvapp",
            theme: .midnightBlue
        )
    }

    var body: some View {
        Button("Top Shelf 展示设置") {
            showTopShelfPicker = true
        }
        .thlTVTopShelfPicker(isPresented: $showTopShelfPicker, configuration: config)
    }
}
```

#### 接收 Top Shelf 卡片点击跳转（可选）

如果希望用户在 Apple TV 桌面点击 Top Shelf 卡片后打开主 App 指定页面，在主 App 配置 `CFBundleURLTypes` 注册你的 `urlScheme`，并处理 `onOpenURL`（SwiftUI）或 `application(_:open:options:)`（UIKit）。

---

## 附录：如果宿主 App 还想支持“运行时切换 App 桌面图标”

虽然 **App 桌面图标** 无法由第三方 Framework 自动注入，但 tvOS 10.2+ 支持宿主 App 在自己工程内预埋备选 `.imagestack` 图标并在运行时切换：

1. **在宿主 App 的 `Assets.xcassets` 中**：
   - 主图标保留为 `AppIcon.brandassets`；
   - 每个备选图标需作为独立的 **`.imagestack`** 放在 `Assets.xcassets` 根目录（例如 `AppIconAlt1.imagestack`、`AppIconAlt2.imagestack`，至少包含 2 个图层如 `Front` / `Back`；⚠️ 注意：`.brandassets` 无法被 `actool` 识别为 tvOS 备选图标，必须是独立的 `.imagestack`）。
2. **在宿主 App Target 的 Build Settings 中**：
   - 将 **Include All App Icon Assets**（`ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS`）设为 **`YES`**（或将图标名填入 `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES`）。
3. **在 `onSelectionSaved` 或业务点击事件中调用系统 API**：

```swift
if UIApplication.shared.supportsAlternateIcons {
    UIApplication.shared.setAlternateIconName("AppIconAlt1") { error in
        if let error = error {
            print("切换桌面图标失败：\(error.localizedDescription)")
        }
    }
}
// 传 nil 可恢复主图标：UIApplication.shared.setAlternateIconName(nil)
```

---

## Demo 示例工程

仓库内 `Example/THLTVTopShelfDemo` 提供了完整的 tvOS 测试 Demo（Bundle ID：`com.never88gone.thltopshelf`），包含主 App 与 Top Shelf Extension，支持切换外部主题色、选择内置 22 套 Top Shelf 原图及「App 原版」模式：

```bash
cd Example/THLTVTopShelfDemo
xcodegen generate
open THLTVTopShelfDemo.xcodeproj
```

一键打包并自动生成 `YYYYMMDDHHMMSS` 构建号（版本号固定 `1.0.0`）上传到 TestFlight 公开测试组：

```bash
./Example/THLTVTopShelfDemo/scripts/release_testflight.sh
```

## 联系方式

- **官网**：[https://www.thltv.com/](https://www.thltv.cn)
- **邮箱**：[support@thltv.com](mailto:support@thltv.com)
- **Telegram 频道**：[https://t.me/tanghulutvos](https://t.me/tanghulutvos)
