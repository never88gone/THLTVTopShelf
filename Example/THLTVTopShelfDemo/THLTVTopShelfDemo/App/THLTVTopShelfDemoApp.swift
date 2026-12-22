import SwiftUI
import UIKit

@main
struct THLTVTopShelfDemoApp: App {
    @State private var incomingDeepLink: String?

    var body: some Scene {
        WindowGroup {
            DemoHomeView(incomingDeepLink: $incomingDeepLink)
                .onAppear {
                    UIApplication.shared.isIdleTimerDisabled = true
                }
                .onOpenURL { url in
                    incomingDeepLink = url.absoluteString
                }
        }
    }
}
