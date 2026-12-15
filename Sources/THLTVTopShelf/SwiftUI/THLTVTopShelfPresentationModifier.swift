import SwiftUI

/// ViewModifier presenting THLTVTopShelfPickerView full-screen in SwiftUI tvOS apps.
public struct THLTVTopShelfPresentationModifier: ViewModifier {
    @Binding private var isPresented: Bool
    private let configuration: THLTVTopShelfConfiguration

    public init(
        isPresented: Binding<Bool>,
        configuration: THLTVTopShelfConfiguration
    ) {
        self._isPresented = isPresented
        self.configuration = configuration
    }

    public func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $isPresented) {
            THLTVTopShelfPickerView(configuration: configuration)
                .ignoresSafeArea()
        }
    }
}
