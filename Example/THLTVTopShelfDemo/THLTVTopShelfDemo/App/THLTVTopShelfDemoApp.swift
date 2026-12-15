import SwiftUI

@main
struct THLTVTopShelfDemoApp: App {
    @State private var incomingDeepLink: String?

    var body: some Scene {
        WindowGroup {
            DemoHomeView(incomingDeepLink: $incomingDeepLink)
                .onOpenURL { url in
                    incomingDeepLink = url.absoluteString
                }
        }
    }
}
