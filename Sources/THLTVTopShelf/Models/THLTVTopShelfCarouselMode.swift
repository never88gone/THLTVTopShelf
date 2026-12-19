import Foundation

/// Presentation mode when Top Shelf uses full-screen carousel style.
public enum THLTVTopShelfCarouselMode: String, Codable, CaseIterable, Hashable, Sendable {
    /// Pure full-screen artwork or video without action buttons or overlay text.
    case pure
    /// Full-screen carousel displaying title, badge, and Play / More Info action buttons.
    case actions
    /// Full-screen carousel displaying expanded metadata details and action buttons.
    case details

    /// Localized title displayed inside the picker's top sub-tab bar.
    public var displayName: String {
        switch self {
        case .pure:
            return "纯净全屏"
        case .actions:
            return "动作入口"
        case .details:
            return "详情简介"
        }
    }
}
