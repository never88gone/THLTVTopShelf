import UIKit
import TVServices

/// Public facade for host tvOS apps to present the Top Shelf picker and manage saved settings.
public final class THLTVTopShelfManager {
    private init() {}

    /// Creates the Top Shelf picker view controller configured with the given options and theme.
    @MainActor
    public static func makePickerViewController(
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()
    ) -> THLTVTopShelfViewController {
        THLTVTopShelfViewController(configuration: configuration)
    }

    /// Presents the Top Shelf picker modally from any view controller.
    @MainActor
    public static func presentPicker(
        from presenter: UIViewController,
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration(),
        animated: Bool = true,
        completion: (() -> Void)? = nil
    ) {
        let controller = makePickerViewController(configuration: configuration)
        controller.modalPresentationStyle = .fullScreen
        presenter.present(controller, animated: animated, completion: completion)
    }

    /// Pushes the Top Shelf picker onto an existing navigation controller.
    @MainActor
    public static func pushPicker(
        onto navigationController: UINavigationController,
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration(),
        animated: Bool = true
    ) {
        let controller = makePickerViewController(configuration: configuration)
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
