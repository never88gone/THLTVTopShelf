# THLTVTopShelf

专为 **tvOS 16.0+** 打造的极简双页面选择组件（**App 图标选择器** + **Top Shelf 展示配置器**），内置 **45 套桌面图标** 与 **35 款 Top Shelf 主题**（含 5 款无缝循环实景动态视频壁纸、4 套实时系统时间时钟与建筑/液态玻璃/水墨等纯享主题），点击即自动保存并生效，同时支持 **Swift Package Manager (SPM)** 与 **CocoaPods**。

---

## 核心页面（极简两步，点选即自动保存）

1. **选择 App 图标页面**（`THLTVAppIconPickerViewController` / `THLTVAppIconPickerView`）
   - 5 列紧凑大屏网格（一屏尽览，左上角 `#01` 序号标记，无多余文字杂讯），点击任意图标卡片后自动调用 `UIApplication.shared.setAlternateIconName` 切换桌面图标并保存状态，无需额外点击“保存”。
2. **自定义桌面 Top Shelf 页面**（`THLTVTopShelfViewController` / `THLTVTopShelfPickerView`）
   - **三种轮播展示样式直接可选**：顶部标签直接支持 **`全屏切换`**、**`卡片切换`**、**`分栏切换`** 以及 **`传图 / 链接`**、**`恢复默认`**，并内置实时桌面轮播预览舞台。
   - **多选组成轮播图**：任意展示样式下均可连续点选多个现有或已上传的图片/视频，自动按序号 `1、2、3...` 组成多图/视频轮播。
   - **分栏聚合与自由切换**：在 `分栏切换` 下支持 `16:9 横卡`、`2:3 竖版海报`、`1:1 正方形` 及 `按分类分栏 / 合并单栏` 切换；在 `全屏切换` 下支持 `无按钮纯图`、`带操作按钮`、`带简介详情` 及栏目标题自定义。
   - **扫码上传照片与视频直链**：支持局域网手机/电脑扫码上传照片，或推送网络图片 / MP4 / HLS 视频直链、试用内置动态视频，并在电视桌面直接播放。

---

## ⚠️ 接入前必读：两个页面的系统前提

| 页面 / 能力 | 宿主 App 需要配合的配置 |
| :--- | :--- |
| **1. 选择 Top Shelf 图标（自动更新主屏顶部栏）** | tvOS 规定只有 App 自带的 **Top Shelf Extension（`.appex`）** 才能向主屏幕提供 Top Shelf。<br>宿主 App 只需：<br>① 主 App 和 Top Shelf Extension **同时引入 `THLTVTopShelf`**；<br>② Extension 的 `ContentProvider` **继承 `THLTVTopShelfContentProvider`**（3 行代码）；<br>③ 两边 `.entitlements` 加同一行 `keychain-access-groups`（**无需修改描述文件**）。 |
| **2. 选择 App 图标（运行时更换桌面图标）** | tvOS 10.2+ 支持 `setAlternateIconName`，但系统要求备选图标必须是独立的 **`.imagestack`（非 `.brandassets`）** 并编译进**宿主 App 自己的 `Assets.xcassets`**，且开启 `Include All App Icon Assets = YES`（Demo 示例工程内含全部 45 套，框架内置 `THLTVAppIconBuiltInCatalog.builtInDemoOptions()`）。<br>**TestFlight / App Store Connect 避坑**：部分版本 Xcode `actool` 会将 tvOS `CFBundleAlternateIcons` 写成字典并触发 `ITMS-90471` 校验报错；建议在主 App Target 添加 Run Script 将构建产物 `Info.plist` 中的 `CFBundleIcons.CFBundleAlternateIcons` 规范化为字符串数组（见下方集成说明或 Demo `project.yml`）。 |

---

## 核心特性

- **内置 45 套桌面图标 + 多主题循环动态壁纸与实时时钟**：包含 15 套极简双层视差几何/玉石/渐变光效图标、5 款 1080p 无缝循环实景动态壁纸（锦鲤清池游动、深海神殿群鱼、雪国极光温泉、海滨樱吹雪铁道、神社红叶光瀑）、暗夜绯红机甲、冰川水晶棱镜、4 套随系统当前时间实时渲染的桌面时钟、6 套纯享壁纸及糖葫芦系列高清原图，并在预览舞台直接支持静音循环视频播放。
- **顶部标签驱动的多样式与多图/视频轮播**：顶部标签支持一键切换 **全屏切换**（无按钮纯图 / 带操作按钮 / 带简介详情）、**卡片切换**（居中圆角大卡）、**分栏切换**（按分类分栏或单栏，支持 16:9 / 2:3 / 1:1）、传图 / 链接、恢复默认，支持实时桌面预览及远程/内置动态视频播放。
- **局域网扫码传图与推送媒体链接**：内置 `NWListener` 上传服务与二维码生成器，手机扫码即可上传照片或推送网络图片 / MP4 / HLS 视频链接到 Apple TV，支持 App Group 共享或 Keychain 跨进程桥接。
- **支持「使用 App 原版 Top Shelf」**：一键切回宿主 App `AppIcon.brandassets` 中的原生 Top Shelf，或回调重写的 `loadOriginalTopShelfContent`。
- **免改描述文件的 Keychain 跨进程同步**：利用 Apple 描述文件自带 `<TeamID>.*` 通配符同步配置，老项目接入 **无需重新生成或修改 `.mobileprovision` 描述文件**。
- **UIKit + SwiftUI 双接入 & 外部主题色传入**：全部颜色集中在唯一文件 `THLTVTopShelfTheme.swift` 内，宿主 App 可直接传入品牌色保持风格一致。
- **tvOS 焦点防裁切布局**：所有网格四周统一留足焦点安全间距（`top: 32, left: 60, bottom: 34, right: 60`）且 `clipsToBounds = false`，卡片聚焦放大与投影绝不被裁断。

---

## 快速集成（4 步接入）

### 第 1 步：引入 THLTVTopShelf（主 App + Top Shelf Extension）

#### Swift Package Manager (SPM)

```swift
dependencies: [
    .package(url: "https://github.com/never88gone/THLTVTopShelf.git", from: "2.3.0")
]
```

> 请将 `THLTVTopShelf` 同时添加到 **主 App Target** 和 **Top Shelf Extension Target**。

#### CocoaPods

```ruby
platform :tvos, '16.0'

target 'YourTVApp' do
  use_frameworks!
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '2.3.0'
end

target 'YourTVAppTopShelf' do
  use_frameworks!
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '2.3.0'
end

# 可选：添加 post_install 钩子，每次 pod install 自动导入 24 套备选桌面图标并完成 Xcode 配置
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

### 一键自动导入全部 24 套备选桌面图标与 Xcode 配置（可选）

如果宿主 App 希望在引入 `THLTVTopShelf` 后**自动导入全部 24 套备选 `.imagestack` 桌面图标并配置好 Xcode 工程**（开启 `Include All App Icon Assets = YES` 并注入防 `ITMS-90471` 规范化脚本）：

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

仓库内 `Example/THLTVTopShelfDemo` 提供了完整的 tvOS Demo（Bundle ID：`com.never88gone.thltopshelf`），内置 **45 套真实可切换的桌面图标** + **35 款 Top Shelf 主题（含无缝循环动态壁纸、实时时钟与纯享壁纸）**：

```bash
cd Example/THLTVTopShelfDemo
xcodegen generate
open THLTVTopShelfDemo.xcodeproj
```

一键打包并自动生成 `YYYYMMDDHHMMSS` 构建号（版本号 `1.0.1`）上传到 TestFlight 公开测试组：

```bash
./Example/THLTVTopShelfDemo/scripts/release_testflight.sh
```

## 联系方式

- **官网**：[https://www.thltv.com/](https://www.thltv.cn)
- **邮箱**：[support@thltv.com](mailto:support@thltv.com)
- **Telegram 频道**：[https://t.me/tanghulutvos](https://t.me/tanghulutvos)
