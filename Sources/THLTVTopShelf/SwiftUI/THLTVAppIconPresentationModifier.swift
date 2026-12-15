import SwiftUI

/// ViewModifier presenting THLTVAppIconPickerView full-screen in SwiftUI tvOS apps.
public struct THLTVAppIconPresentationModifier: ViewModifier {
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
            THLTVAppIconPickerView(configuration: configuration)
                .ignoresSafeArea()
        }
    }
}
