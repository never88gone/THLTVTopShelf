# THLTVTopShelf

专为 **tvOS 16.0+** 打造的极简双页面选择组件（**App 图标选择器** + **Top Shelf 图标选择器**），内置 **19 套糖葫芦系列高清原图**，点击即自动保存并生效，同时支持 **Swift Package Manager (SPM)** 与 **CocoaPods**。

---

## 核心页面（极简两步，点选即自动保存）

1. **选择 App 图标页面**（`THLTVAppIconPickerViewController` / `THLTVAppIconPickerView`）
   - 3 列大屏卡片网格，点击任意图标卡片后自动调用 `UIApplication.shared.setAlternateIconName` 切换桌面图标并保存状态，无需额外点击“保存”。
2. **配置 Top Shelf 展示页面**（`THLTVTopShelfViewController` / `THLTVTopShelfPickerView`）
   - **顶部多标签切换样式**：顶部提供 `全屏轮播`、`横幅展示`、`卡片入口`（`16:9 宽屏` / `2:3 海报` / `1:1 方形`）、`上传图片/视频`、`App 原版` 五大标签。
   - **多选组成轮播图**：在 `全屏轮播` 下支持连续点选多个现有或已上传的图片/视频，自动按序号 `1、2、3...` 组成多图/视频轮播。
   - **扫码上传图片与视频**：支持局域网手机/电脑扫码上传本地图片与视频（或添加网络图片/MP4/HLS 视频直链），并通过 App Group 或 Keychain 跨进程同步至 Top Shelf 扩展播放。
   - **配置卡片入口与样式**：支持切换 `纯净全屏`、`动作入口`、`详情简介` 模式，并可自定义分组标题、卡片标题、简介、角标、跳转链接与播放路径。

---

## ⚠️ 接入前必读：两个页面的系统前提

| 页面 / 能力 | 宿主 App 需要配合的配置 |
| :--- | :--- |
| **1. 选择 Top Shelf 图标（自动更新主屏顶部栏）** | tvOS 规定只有 App 自带的 **Top Shelf Extension（`.appex`）** 才能向主屏幕提供 Top Shelf。<br>宿主 App 只需：<br>① 主 App 和 Top Shelf Extension **同时引入 `THLTVTopShelf`**；<br>② Extension 的 `ContentProvider` **继承 `THLTVTopShelfContentProvider`**（3 行代码）；<br>③ 两边 `.entitlements` 加同一行 `keychain-access-groups`（**无需修改描述文件**）。 |
| **2. 选择 App 图标（运行时更换桌面图标）** | tvOS 10.2+ 支持 `setAlternateIconName`，但系统要求备选图标必须是独立的 **`.imagestack`（非 `.brandassets`）** 并编译进**宿主 App 自己的 `Assets.xcassets`**，且开启 `Include All App Icon Assets = YES`（Demo 示例工程内含全部 19 套，框架内置 `THLTVAppIconBuiltInCatalog.builtInDemoOptions()`）。<br>**TestFlight / App Store Connect 避坑**：部分版本 Xcode `actool` 会将 tvOS `CFBundleAlternateIcons` 写成字典并触发 `ITMS-90471` 校验报错；建议在主 App Target 添加 Run Script 将构建产物 `Info.plist` 中的 `CFBundleIcons.CFBundleAlternateIcons` 规范化为字符串数组（见下方集成说明或 Demo `project.yml`）。 |

---

## 核心特性

- **内置 19 套糖葫芦全系列 Top Shelf 原图**：收录流光玻璃、翡翠玻璃及糖葫芦影音、音乐、浏览器、投屏等 19 套高清横幅图，开箱即用。
- **顶部标签驱动的多样式与多图/视频轮播**：顶部标签支持一键切换全屏轮播（纯净/动作入口/详情简介）、横幅展示、卡片入口（16:9 / 2:3 / 1:1）、上传图片/视频、App 原版，支持多选组成轮播并支持远程/本地视频预览轮播。
- **局域网扫码上传图片与视频**：内置 `NWListener` 上传服务与二维码生成器，手机扫码即可上传图片或 MP4/MOV 视频到 Apple TV，支持 App Group 共享或 Keychain 跨进程桥接。
- **支持「使用 App 原版 Top Shelf」**：一键切回宿主 App `AppIcon.brandassets` 中的原生 Top Shelf，或回调重写的 `loadOriginalTopShelfContent`。
- **免改描述文件的 Keychain 跨进程同步**：利用 Apple 描述文件自带 `<TeamID>.*` 通配符同步配置，老项目接入 **无需重新生成或修改 `.mobileprovision` 描述文件**。
- **UIKit + SwiftUI 双接入 & 外部主题色传入**：全部颜色集中在唯一文件 `THLTVTopShelfTheme.swift` 内，宿主 App 可直接传入品牌色保持风格一致。
- **tvOS 焦点防裁切布局**：所有网格四周统一留足焦点安全间距（`top: 40, left: 80, bottom: 48, right: 80`）且 `clipsToBounds = false`，卡片聚焦放大与投影绝不被裁断。

---

## 快速集成（4 步接入）

### 第 1 步：引入 THLTVTopShelf（主 App + Top Shelf Extension）

#### Swift Package Manager (SPM)

```swift
dependencies: [
    .package(url: "https://github.com/never88gone/THLTVTopShelf.git", from: "2.1.3")
]
```

> 请将 `THLTVTopShelf` 同时添加到 **主 App Target** 和 **Top Shelf Extension Target**。

#### CocoaPods

```ruby
platform :tvos, '16.0'

target 'YourTVApp' do
  use_frameworks!
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '2.1.3'
end

target 'YourTVAppTopShelf' do
  use_frameworks!
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '2.1.3'
end

# 可选：添加 post_install 钩子，每次 pod install 自动导入 18 套桌面图标并完成 Xcode 配置
post_install do |installer|
  system("bash Pods/THLTVTopShelf/Scripts/install_app_icons.sh")
end
```

---

### 第 2 步：配置 Top Shelf Extension（3 行代码）

在 Xcode 新建（或打开已有）**TV Services Extension** Target 的 `ContentProvider.swift`：

```swift
import TVServices
import THLTVTopShelf

final class ContentProvider: THLTVTopShelfContentProvider {
    override var keychainAccessGroup: String? {
        "YOUR_TEAM_ID.com.yourcompany.yourtvapp.topshelf.shared"
    }

    override var appDisplayName: String? {
        "我的影院"
    }

    override var urlScheme: String? {
        "yourtvapp"
    }
}
```

---

### 第 3 步：配置共享 Keychain Access Group（免改描述文件）

为主 App 和 Top Shelf Extension 各自的 `.entitlements` 添加同一条组名（无需改动 Apple 开发者后台与 `.mobileprovision` 描述文件）：

```xml
<key>keychain-access-groups</key>
<array>
    <string>$(AppIdentifierPrefix)com.yourcompany.yourtvapp.topshelf.shared</string>
</array>
```

---

### 第 4 步：在主 App 跳转到两个选择页面

#### 方式 A：UIKit 跳转

```swift
import UIKit
import THLTVTopShelf

final class SettingsViewController: UIViewController {
    private var config: THLTVTopShelfConfiguration {
        let theme = THLTVTopShelfTheme.custom(accentColor: .systemOrange)
        return THLTVTopShelfConfiguration(
            keychainAccessGroup: "YOUR_TEAM_ID.com.yourcompany.yourtvapp.topshelf.shared",
            appDisplayName: "我的影院",
            urlScheme: "yourtvapp",
            theme: theme,
            appIconOptions: [
                THLTVAppIconOption(id: "default", title: "默认图标", alternateIconName: nil),
                THLTVAppIconOption(id: "alt1", title: "翡翠版", alternateIconName: "AppIconEmerald", bundledPreviewImageName: "ts_thlemerald.jpg")
            ]
        )
    }

    func openAppIconPicker() {
        THLTVTopShelfManager.presentAppIconPicker(from: self, configuration: config)
    }

    func openTopShelfPicker() {
        THLTVTopShelfManager.presentTopShelfPicker(from: self, configuration: config)
    }
}
```

#### 方式 B：SwiftUI 跳转

```swift
import SwiftUI
import THLTVTopShelf

struct SettingsView: View {
    @State private var showAppIconPicker = false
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
        VStack(spacing: 24) {
            Button("选择 App 图标") { showAppIconPicker = true }
            Button("选择 Top Shelf 图标") { showTopShelfPicker = true }
        }
        .thlTVAppIconPicker(isPresented: $showAppIconPicker, configuration: config)
        .thlTVTopShelfPicker(isPresented: $showTopShelfPicker, configuration: config)
    }
}
```

---

### 一键自动导入全部 18 套桌面图标与 Xcode 配置（可选）

如果宿主 App 希望在引入 `THLTVTopShelf` 后**自动导入全部 18 套 `.imagestack` 桌面图标并配置好 Xcode 工程**（开启 `Include All App Icon Assets = YES` 并注入防 `ITMS-90471` 规范化脚本）：

- **CocoaPods**：在 `Podfile` 的 `post_install` 中加入 `system("bash Pods/THLTVTopShelf/Scripts/install_app_icons.sh")`，执行 `pod install` 时自动同步。
- **SwiftPM / 手动执行**：在宿主工程根目录运行一次自动脚本即可：

```bash
bash /path/to/THLTVTopShelf/Scripts/install_app_icons.sh
```

> 也可通过 `--project`、`--xcassets`、`--target` 显式指定目标工程与资源目录。

### 附：手动接入防 `ITMS-90471` 规范化脚本（可选）

若宿主 App 同时接入桌面图标切换并在上架 / TestFlight 遇到 `ITMS-90471: Missing Image Asset (Alternate Icon)`，可在主 App Target 的 **Build Phases -> New Run Script Phase** 中添加：

```bash
PLIST_PATH="${TARGET_BUILD_DIR}/${INFOPLIST_PATH}"
if [ -f "${PLIST_PATH}" ]; then
  /usr/bin/python3 - "${PLIST_PATH}" <<'PY'
import plistlib, sys
p = sys.argv[1]
with open(p, "rb") as f:
    pl = plistlib.load(f)
alt = (pl.get("CFBundleIcons") or {}).get("CFBundleAlternateIcons")
if isinstance(alt, dict) and alt:
    pl["CFBundleIcons"]["CFBundleAlternateIcons"] = sorted(alt.keys())
    with open(p, "wb") as f:
        plistlib.dump(pl, f)
PY
fi
```

---

## Demo 示例工程

仓库内 `Example/THLTVTopShelfDemo` 提供了完整的 tvOS Demo（Bundle ID：`com.never88gone.thltopshelf`），内置 **19 套真实可切换的 `.imagestack` 桌面图标** + **19 套糖葫芦全屏 Top Shelf 横幅**：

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
