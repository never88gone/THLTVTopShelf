import SwiftUI
import UIKit

/// SwiftUI wrapper bridging THLTVAppIconPickerViewController for SwiftUI-based tvOS apps.
public struct THLTVAppIconPickerView: UIViewControllerRepresentable {
    private let configuration: THLTVTopShelfConfiguration

    public init(configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()) {
        self.configuration = configuration
    }

    public func makeUIViewController(context: Context) -> THLTVAppIconPickerViewController {
        THLTVAppIconPickerViewController(configuration: configuration)
    }

    public func updateUIViewController(
        _ uiViewController: THLTVAppIconPickerViewController,
        context: Context
    ) {
        // Configuration is immutable per picker presentation.
    }
}
