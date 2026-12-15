# THLTVTopShelf

专为 **tvOS 16.0+** 打造的通用 Top Shelf 选择器、内置视觉方案库与 Top Shelf Extension 渲染组件，同时支持 **Swift Package Manager (SPM)** 与 **CocoaPods**。

## 核心特性

- **内置 20 套真实糖葫芦系列 Top Shelf 原图**：框架已直接打包收录来自糖葫芦影音、音乐、浏览器、投屏等系列的 20 套真实 Top Shelf 高清横幅图 + 矢量艺术主题，不同 App 引入即可使用，同时支持注入自定义条目与远程/本地封面。
- **支持「使用 App 原版 Top Shelf」一键切换**：用户可在选择器中随时切回 **「App 原版」**（自动由系统渲染宿主 App `AppIcon.brandassets` 原生静态 Top Shelf，或回调宿主重写的 `loadOriginalTopShelfContent` 保留原动态逻辑）。
- **免改描述文件的 Keychain 跨进程同步（方案 1）**：基于 Apple 描述文件默认自带的 `<TeamID>.*` 通配符实现跨进程配置同步，老项目接入 **无需修改或重新签发 `.mobileprovision` 描述文件**，仅在 `.entitlements` 添加一行共享组即可。
- **实时所见即所得预览**：在 tvOS 选择器页面内支持实时预览 `App 原版`、`Sectioned`（卡片分组）、`Inset`（内嵌横幅）和 `Carousel`（全屏轮播）以及不同卡片比例。
- **UIKit + SwiftUI 双接入**：UIKit 主控制器提供完整 Siri Remote 焦点体验，同时提供 `THLTVTopShelfPickerView` 与 `.thlTVTopShelfPicker(...)` SwiftUI 便捷封装。
- **外部主题颜色可配置**：全库所有颜色集中定义于 `THLTVTopShelfTheme.swift` 一个文件内，支持主 App 传入品牌主题色，保持与主 App 视觉风格完全一致。
- **tvOS 焦点防裁切布局**：所有卡片列表统一强制应用上下左右四周焦点安全留白（`THLTVTopShelfLayoutMetrics.cardListEdgeInsets`）与 `clipsToBounds = false`，卡片聚焦放大与阴影绝不会被父视图截断。
- **App Group 跨进程同步 & 3 行接入 Extension**：保存后自动渲染高清 PNG 写入 App Group 共享容器并通知系统刷新，Extension 仅需继承 `THLTVTopShelfContentProvider` 即可展示。

## 目录结构

```text
Sources/THLTVTopShelf/
├── BuiltIn/           # 内置 Top Shelf 方案库与矢量海报渲染器
├── Core/              # 统一对外入口 Manager 与 tvOS 焦点安全间距常量
├── Extension/         # Top Shelf Extension 内容构建器与 Provider 基类
├── Models/            # 风格、比例、条目、方案、配置与持久化模型
├── Storage/           # App Group 持久化、共享图片缓存与远程图片加载器
├── SwiftUI/           # SwiftUI 兼容视图与 ViewModifier
├── Theme/             # 全库唯一颜色定义文件 THLTVTopShelfTheme.swift
├── ViewControllers/   # UIKit 主配置选择器控制器
├── ViewModels/        # 选择器状态管理与交互逻辑
└── Views/             # 顶部栏、实时预览、可聚焦卡片与横向列表容器
```

## 安装接入

### Swift Package Manager (SPM)

在 Xcode 中选择 `File -> Add Package Dependencies...`，或在 `Package.swift` 中添加：

```swift
dependencies: [
    .package(url: "https://github.com/never88gone/THLTVTopShelf.git", from: "1.2.0")
]
```

同时将 `THLTVTopShelf` 添加到主 App Target 和 Top Shelf Extension Target。

### CocoaPods

在 `Podfile` 中为 tvOS 主 App 和 Top Shelf Extension 同时引入：

```ruby
platform :tvos, '16.0'

target 'YourTVApp' do
  use_frameworks!
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '1.2.0'
end

target 'YourTVAppTopShelf' do
  use_frameworks!
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '1.2.0'
end
```

## 快速使用（推荐方案 1：免改描述文件）

Apple 签发的每一份普通描述文件都天然自带 `keychain-access-groups = ["<TeamID>.*"]`，因此接入本库时**无需去苹果后台勾选 App Group，也无需更换原有 `.mobileprovision` 描述文件**。

### 0. 为主 App 和 Top Shelf Extension 的 `.entitlements` 添加共享 Keychain 组

在两个 Target 的 `.entitlements` 文件中加入同一行（无需改动描述文件）：

```xml
<key>keychain-access-groups</key>
<array>
    <string>$(AppIdentifierPrefix)com.yourcompany.yourtvapp.topshelf.shared</string>
</array>
```

### 1. 主 App 跳转 Top Shelf 选择器（UIKit）

```swift
import UIKit
import THLTVTopShelf

let theme = THLTVTopShelfTheme.custom(
    accentColor: yourAppBrandColor,
    backgroundColor: yourAppBackgroundColor
)

let config = THLTVTopShelfConfiguration(
    keychainAccessGroup: "$(AppIdentifierPrefix)com.yourcompany.yourtvapp.topshelf.shared", // 或者直接写 "<TeamID>.com.yourcompany.yourtvapp.topshelf.shared"
    appDisplayName: "我的影院",
    urlScheme: "yourtvapp",
    theme: theme
) { savedSelection in
    print("已保存 Top Shelf 风格：\(savedSelection.style.displayName)")
}

THLTVTopShelfManager.presentPicker(from: self, configuration: config)
```

> 提示：如果在运行时不方便用 `$(AppIdentifierPrefix)`，直接把 `<TeamID>.com.yourcompany.yourtvapp.topshelf.shared` 传给 `keychainAccessGroup`（与 `Info.plist`/`entitlements` 中的实际组名一致）即可。

### 2. 主 App 跳转 Top Shelf 选择器（SwiftUI）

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
        Button("配置 Top Shelf") {
            showTopShelfPicker = true
        }
        .thlTVTopShelfPicker(isPresented: $showTopShelfPicker, configuration: config)
    }
}
```

### 3. Top Shelf Extension 接入（3 行代码）

在你的 tvOS Top Shelf Extension Target 中修改 `ContentProvider.swift`：

```swift
import THLTVTopShelf

final class ContentProvider: THLTVTopShelfContentProvider {
    override var keychainAccessGroup: String? {
        "YOUR_TEAM_ID.com.yourcompany.yourtvapp.topshelf.shared"
    }

    override var urlScheme: String? {
        "yourtvapp"
    }

    // 可选：如果主 App 原本自带动态 Top Shelf 逻辑，重写此方法；
    // 不重写时，用户选择「App 原版」会自动显示 Assets.xcassets 中的静态 Top Shelf 图片。
    // override func loadOriginalTopShelfContent(completionHandler: @escaping (TVTopShelfContent?) -> Void) {
    //     super.loadOriginalTopShelfContent(completionHandler: completionHandler)
    // }
}
```

> 若宿主 App 已经配置好了 App Group，也可以继续使用 `appGroupIdentifier`（两者可单独或同时使用）。

## Demo 示例工程

仓库内 `Example/THLTVTopShelfDemo` 提供了完整的 tvOS 测试 Demo（Bundle ID：`com.never88gone.thltopshelf`），包含主 App 与 Top Shelf Extension，支持切换外部主题色、选择内置 20 套 Top Shelf 原图并实时刷新 Apple TV 桌面 Top Shelf：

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
