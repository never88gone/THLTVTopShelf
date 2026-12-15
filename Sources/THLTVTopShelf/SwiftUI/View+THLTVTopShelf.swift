import SwiftUI

public extension View {
    /// Presents the tvOS Top Shelf picker full-screen when `isPresented` becomes true.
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

    /// Presents the tvOS App Icon picker full-screen when `isPresented` becomes true.
    func thlTVAppIconPicker(
        isPresented: Binding<Bool>,
        configuration: THLTVTopShelfConfiguration = THLTVTopShelfConfiguration()
    ) -> some View {
        modifier(
            THLTVAppIconPresentationModifier(
                isPresented: isPresented,
                configuration: configuration
            )
        )
    }
}
