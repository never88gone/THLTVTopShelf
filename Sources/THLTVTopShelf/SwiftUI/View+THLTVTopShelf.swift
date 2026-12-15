import SwiftUI

public extension View {
    /// Presents the tvOS Top Shelf configurator full-screen when `isPresented` becomes true.
    func thlTVTopShelfPicker(
        isPresented: Binding<Bool>,
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()
    ) -> some View {
        modifier(
            THLTVTopShelfPresentationModifier(
                isPresented: isPresented,
                configuration: configuration
            )
        )
    }
}
