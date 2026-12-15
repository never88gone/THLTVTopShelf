import UIKit

/// ViewModel for the App Icon picker page where tapping any icon immediately applies and saves it.
public final class THLTVAppIconPickerViewModel {
    public let configuration: THLTVTopShelfConfiguration
    public private(set) var iconOptions: [THLTVAppIconOption] = []
    public private(set) var selectedIconID: String

    private let userDefaults: UserDefaults
    private var iconStorageKey: String {
        "\(configuration.storageKey).selectedAppIconID"
    }

    public var onStateChanged: (() -> Void)?
    public var onStatusMessage: ((String) -> Void)?

    public init(configuration: THLTVTopShelfConfiguration) {
        self.configuration = configuration
        if let groupID = configuration.appGroupIdentifier,
           !groupID.isEmpty,
           let shared = UserDefaults(suiteName: groupID) {
            self.userDefaults = shared
        } else {
            self.userDefaults = .standard
        }

        let options = Self.buildOptions(from: configuration)
        self.iconOptions = options

        let currentAltName = UIApplication.shared.alternateIconName
        if let matched = options.first(where: { $0.alternateIconName == currentAltName }) {
            self.selectedIconID = matched.id
        } else if let savedID = userDefaults.string(forKey: "\(configuration.storageKey).selectedAppIconID"),
                  options.contains(where: { $0.id == savedID }) {
            self.selectedIconID = savedID
        } else {
            self.selectedIconID = options.first?.id ?? "default"
        }
    }

    /// Selects the given App Icon option, applies it via `UIApplication.setAlternateIconName`, and persists state.
    @MainActor
    public func selectIconAndSave(_ option: THLTVAppIconOption) {
        if !UIApplication.shared.supportsAlternateIcons {
            selectedIconID = option.id
            userDefaults.set(option.id, forKey: iconStorageKey)
            configuration.onAppIconChanged?(option)
            onStateChanged?()
            onStatusMessage?("当前环境不支持动态替换系统图标，已记录选择「\(option.title)」")
            return
        }

        Task { @MainActor [weak self] in
            guard let self = self else { return }
            do {
                try await UIApplication.shared.setAlternateIconName(option.alternateIconName)
                self.selectedIconID = option.id
                self.userDefaults.set(option.id, forKey: self.iconStorageKey)
                self.configuration.onAppIconChanged?(option)
                self.onStateChanged?()
                self.onStatusMessage?("已更换并保存桌面图标为「\(option.title)」")
            } catch {
                self.onStatusMessage?("图标切换失败：\(error.localizedDescription)")
            }
        }
    }

    private static func buildOptions(from configuration: THLTVTopShelfConfiguration) -> [THLTVAppIconOption] {
        if !configuration.appIconOptions.isEmpty {
            return configuration.appIconOptions
        }

        let appName = configuration.appDisplayName ?? "默认"
        return [
            THLTVAppIconOption(
                id: "icon.primary",
                title: "\(appName) 默认图标",
                subtitle: "使用应用出厂主图标",
                alternateIconName: nil,
                previewImageName: configuration.originalTopShelfPreviewImageName,
                bundledPreviewImageName: "ts_thlglass.jpg"
            )
        ]
    }
}
