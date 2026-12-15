import SwiftUI
import UIKit

/// SwiftUI wrapper bridging THLTVTopShelfViewController for SwiftUI-based tvOS apps.
public struct THLTVTopShelfPickerView: UIViewControllerRepresentable {
    private let configuration: THLTVTopShelfConfiguration

    public init(configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()) {
        self.configuration = configuration
    }

    public func makeUIViewController(context: Context) -> THLTVTopShelfViewController {
        THLTVTopShelfViewController(configuration: configuration)
    }

    public func updateUIViewController(
        _ uiViewController: THLTVTopShelfViewController,
        context: Context
    ) {
        // Configuration is immutable per picker presentation.
    }
}
