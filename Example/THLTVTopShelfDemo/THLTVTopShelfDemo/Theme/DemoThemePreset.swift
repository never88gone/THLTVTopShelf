import UIKit
import SwiftUI
import THLTVTopShelf

/// Centralized theme presets for the Demo App to showcase host-injected color theming.
enum DemoThemePreset: String, CaseIterable, Identifiable {
    case darkDefault
    case midnightBlue
    case cinemaGold

    var id: String { rawValue }

    var title: String {
        switch self {
        case .darkDefault:
            return "ROG 玩家国度（默认）"
        case .midnightBlue:
            return "午夜海蓝主题"
        case .cinemaGold:
            return "黑金影院主题"
        }
    }

    var subtitle: String {
        switch self {
        case .darkDefault:
            return "暗夜碳黑 × 激光绯红 · ROG 电竞机甲风格"
        case .midnightBlue:
            return "深海蓝渐变基调 · 适合影视与浏览器 App"
        case .cinemaGold:
            return "暖金典藏基调 · 适合会员影院与精品展示"
        }
    }

    var theme: THLTVTopShelfTheme {
        switch self {
        case .darkDefault:
            return .darkDefault
        case .midnightBlue:
            return .midnightBlue
        case .cinemaGold:
            return .cinemaGold
        }
    }

    var editionBadge: String {
        switch self {
        case .darkDefault:
            return "ROG EDITION"
        case .midnightBlue:
            return "BLUE EDITION"
        case .cinemaGold:
            return "GOLD EDITION"
        }
    }

    var swiftUIBackground: Color {
        Color(uiColor: theme.backgroundColor)
    }

    var swiftUITransparent: Color {
        Color(uiColor: theme.transparentColor)
    }

    var swiftUICardBackground: Color {
        Color(uiColor: theme.cardBackgroundColor)
    }

    var swiftUISecondaryBackground: Color {
        Color(uiColor: theme.secondaryBackgroundColor)
    }

    var swiftUIAccent: Color {
        Color(uiColor: theme.accentColor)
    }

    var swiftUIAccentGlow: Color {
        Color(uiColor: theme.accentGlowColor)
    }

    var swiftUIGridLine: Color {
        Color(uiColor: theme.gridLineColor)
    }

    var swiftUIBorder: Color {
        Color(uiColor: theme.borderColor)
    }

    var swiftUIPrimaryText: Color {
        Color(uiColor: theme.primaryTextColor)
    }

    var swiftUISecondaryText: Color {
        Color(uiColor: theme.secondaryTextColor)
    }
}
