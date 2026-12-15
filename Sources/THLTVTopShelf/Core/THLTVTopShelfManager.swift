import UIKit
import TVServices

/// Public facade for host tvOS apps to present the App Icon picker or Top Shelf picker.
public final class THLTVTopShelfManager {
    private init() {}

    /// Creates the Top Shelf picker view controller (auto-saves immediately on tap).
    @MainActor
    public static func makeTopShelfPickerViewController(
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()
    ) -> THLTVTopShelfViewController {
        THLTVTopShelfViewController(configuration: configuration)
    }

    /// Presents the Top Shelf picker modally from any view controller.
    @MainActor
    public static func presentTopShelfPicker(
        from presenter: UIViewController,
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration(),
        animated: Bool = true,
        completion: (() -> Void)? = nil
    ) {
        let controller = makeTopShelfPickerViewController(configuration: configuration)
        controller.modalPresentationStyle = .fullScreen
        presenter.present(controller, animated: animated, completion: completion)
    }

    /// Creates the App Icon picker view controller (auto-applies & saves immediately on tap).
    @MainActor
    public static func makeAppIconPickerViewController(
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()
    ) -> THLTVAppIconPickerViewController {
        THLTVAppIconPickerViewController(configuration: configuration)
    }

    /// Presents the App Icon picker modally from any view controller.
    @MainActor
    public static func presentAppIconPicker(
        from presenter: UIViewController,
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration(),
        animated: Bool = true,
        completion: (() -> Void)? = nil
    ) {
        let controller = makeAppIconPickerViewController(configuration: configuration)
        controller.modalPresentationStyle = .fullScreen
        presenter.present(controller, animated: animated, completion: completion)
    }

    /// Legacy alias for `makeTopShelfPickerViewController`.
    @MainActor
    public static func makePickerViewController(
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()
    ) -> THLTVTopShelfViewController {
        makeTopShelfPickerViewController(configuration: configuration)
    }

    /// Legacy alias for `presentTopShelfPicker`.
    @MainActor
    public static func presentPicker(
        from presenter: UIViewController,
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration(),
        animated: Bool = true,
        completion: (() -> Void)? = nil
    ) {
        presentTopShelfPicker(
            from: presenter,
            configuration: configuration,
            animated: animated,
            completion: completion
        )
    }

    /// Pushes the Top Shelf picker onto an existing navigation controller.
    @MainActor
    public static func pushPicker(
        onto navigationController: UINavigationController,
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration(),
        animated: Bool = true
    ) {
        let controller = makeTopShelfPickerViewController(configuration: configuration)
        navigationController.pushViewController(controller, animated: animated)
    }

    /// Loads the currently persisted selection for the given App Group / Keychain group and key.
    public static func currentSelection(
        appGroupIdentifier: String? = nil,
        keychainAccessGroup: String? = nil,
        storageKey: String = "com.thl.tvtopshelf.selection"
    ) -> THLTVTopShelfSelection? {
        let storage = THLTVTopShelfStorage(
            appGroupIdentifier: appGroupIdentifier,
            keychainAccessGroup: keychainAccessGroup,
            storageKey: storageKey
        )
        return storage.loadSelection()
    }

    /// Requests tvOS to reload the host app's Top Shelf Extension immediately.
    public static func notifySystemTopShelfChanged() {
        TVTopShelfContentProvider.topShelfContentDidChange()
    }
}
