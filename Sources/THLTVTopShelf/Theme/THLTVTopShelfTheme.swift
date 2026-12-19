import UIKit
import SwiftUI

/// Centralized color theme for THLTVTopShelf.
/// This is the ONLY file in the module allowed to define colors.
public final class THLTVTopShelfTheme: @unchecked Sendable {
    public let backgroundColor: UIColor
    public let secondaryBackgroundColor: UIColor
    public let cardBackgroundColor: UIColor
    public let cardFocusedBackgroundColor: UIColor
    public let primaryTextColor: UIColor
    public let secondaryTextColor: UIColor
    public let accentColor: UIColor
    public let accentTextColor: UIColor
    public let borderColor: UIColor
    public let focusedBorderColor: UIColor
    public let badgeBackgroundColor: UIColor
    public let badgeTextColor: UIColor
    public let buttonBackgroundColor: UIColor
    public let buttonFocusedBackgroundColor: UIColor
    public let buttonTextColor: UIColor
    public let buttonFocusedTextColor: UIColor
    public let secondaryButtonBackgroundColor: UIColor
    public let secondaryButtonFocusedBackgroundColor: UIColor
    public let chipBackgroundColor: UIColor
    public let chipSelectedBackgroundColor: UIColor
    public let chipFocusedBackgroundColor: UIColor
    public let chipFocusedTextColor: UIColor
    public let shadowColor: UIColor
    public let previewContainerBackgroundColor: UIColor
    public let previewScreenBackgroundColor: UIColor
    public let previewOverlayColor: UIColor
    public let artworkBackdropColor: UIColor
    public let dividerColor: UIColor
    public let transparentColor: UIColor
    public let successColor: UIColor
    public let toastBackgroundColor: UIColor
    public let artworkPrimaryTextColor: UIColor
    public let artworkSecondaryTextColor: UIColor
    public let artworkBadgeBackgroundColor: UIColor
    public let artworkGlowColor: UIColor
    public let qrForegroundColor: UIColor
    public let qrBackgroundColor: UIColor
    public let videoBadgeBackgroundColor: UIColor
    public let orderBadgeBackgroundColor: UIColor
    public let warningTextColor: UIColor
    public let destructiveBackgroundColor: UIColor
    public let inputFieldBackgroundColor: UIColor

    public init(
        backgroundColor: UIColor = UIColor(red: 0.05, green: 0.06, blue: 0.09, alpha: 1.0),
        secondaryBackgroundColor: UIColor = UIColor(red: 0.10, green: 0.12, blue: 0.17, alpha: 1.0),
        cardBackgroundColor: UIColor = UIColor(red: 0.13, green: 0.15, blue: 0.21, alpha: 0.96),
        cardFocusedBackgroundColor: UIColor = UIColor(red: 0.19, green: 0.23, blue: 0.33, alpha: 1.0),
        primaryTextColor: UIColor = UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1.0),
        secondaryTextColor: UIColor = UIColor(red: 0.67, green: 0.72, blue: 0.81, alpha: 1.0),
        accentColor: UIColor = UIColor(red: 0.24, green: 0.58, blue: 1.00, alpha: 1.0),
        accentTextColor: UIColor = UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 1.0),
        borderColor: UIColor = UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 0.12),
        focusedBorderColor: UIColor = UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 0.94),
        badgeBackgroundColor: UIColor = UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 0.13),
        badgeTextColor: UIColor = UIColor(red: 0.95, green: 0.97, blue: 1.00, alpha: 1.0),
        buttonBackgroundColor: UIColor = UIColor(red: 0.24, green: 0.58, blue: 1.00, alpha: 1.0),
        buttonFocusedBackgroundColor: UIColor = UIColor(red: 0.97, green: 0.98, blue: 1.00, alpha: 1.0),
        buttonTextColor: UIColor = UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 1.0),
        buttonFocusedTextColor: UIColor = UIColor(red: 0.06, green: 0.08, blue: 0.12, alpha: 1.0),
        secondaryButtonBackgroundColor: UIColor = UIColor(red: 0.16, green: 0.19, blue: 0.27, alpha: 1.0),
        secondaryButtonFocusedBackgroundColor: UIColor = UIColor(red: 0.95, green: 0.96, blue: 0.99, alpha: 1.0),
        chipBackgroundColor: UIColor = UIColor(red: 0.14, green: 0.16, blue: 0.23, alpha: 0.92),
        chipSelectedBackgroundColor: UIColor = UIColor(red: 0.24, green: 0.58, blue: 1.00, alpha: 0.24),
        chipFocusedBackgroundColor: UIColor = UIColor(red: 0.97, green: 0.98, blue: 1.00, alpha: 1.0),
        chipFocusedTextColor: UIColor = UIColor(red: 0.06, green: 0.08, blue: 0.12, alpha: 1.0),
        shadowColor: UIColor = UIColor(red: 0.00, green: 0.00, blue: 0.00, alpha: 0.58),
        previewContainerBackgroundColor: UIColor = UIColor(red: 0.08, green: 0.10, blue: 0.15, alpha: 1.0),
        previewScreenBackgroundColor: UIColor = UIColor(red: 0.03, green: 0.04, blue: 0.07, alpha: 1.0),
        previewOverlayColor: UIColor = UIColor(red: 0.02, green: 0.03, blue: 0.05, alpha: 0.64),
        artworkBackdropColor: UIColor = UIColor(red: 0.06, green: 0.08, blue: 0.13, alpha: 1.0),
        dividerColor: UIColor = UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 0.11),
        transparentColor: UIColor = UIColor(red: 0.00, green: 0.00, blue: 0.00, alpha: 0.0),
        successColor: UIColor = UIColor(red: 0.20, green: 0.78, blue: 0.48, alpha: 1.0),
        toastBackgroundColor: UIColor = UIColor(red: 0.12, green: 0.28, blue: 0.20, alpha: 0.95),
        artworkPrimaryTextColor: UIColor = UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 1.0),
        artworkSecondaryTextColor: UIColor = UIColor(red: 0.92, green: 0.94, blue: 0.98, alpha: 0.85),
        artworkBadgeBackgroundColor: UIColor = UIColor(red: 0.00, green: 0.00, blue: 0.00, alpha: 0.36),
        artworkGlowColor: UIColor = UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 0.18),
        qrForegroundColor: UIColor = UIColor(red: 0.04, green: 0.06, blue: 0.10, alpha: 1.0),
        qrBackgroundColor: UIColor = UIColor(red: 0.98, green: 0.99, blue: 1.00, alpha: 1.0),
        videoBadgeBackgroundColor: UIColor = UIColor(red: 0.54, green: 0.24, blue: 0.90, alpha: 0.92),
        orderBadgeBackgroundColor: UIColor = UIColor(red: 0.24, green: 0.58, blue: 1.00, alpha: 0.96),
        warningTextColor: UIColor = UIColor(red: 1.00, green: 0.78, blue: 0.28, alpha: 1.0),
        destructiveBackgroundColor: UIColor = UIColor(red: 0.76, green: 0.20, blue: 0.24, alpha: 0.92),
        inputFieldBackgroundColor: UIColor = UIColor(red: 0.11, green: 0.13, blue: 0.19, alpha: 1.0)
    ) {
        self.backgroundColor = backgroundColor
        self.secondaryBackgroundColor = secondaryBackgroundColor
        self.cardBackgroundColor = cardBackgroundColor
        self.cardFocusedBackgroundColor = cardFocusedBackgroundColor
        self.primaryTextColor = primaryTextColor
        self.secondaryTextColor = secondaryTextColor
        self.accentColor = accentColor
        self.accentTextColor = accentTextColor
        self.borderColor = borderColor
        self.focusedBorderColor = focusedBorderColor
        self.badgeBackgroundColor = badgeBackgroundColor
        self.badgeTextColor = badgeTextColor
        self.buttonBackgroundColor = buttonBackgroundColor
        self.buttonFocusedBackgroundColor = buttonFocusedBackgroundColor
        self.buttonTextColor = buttonTextColor
        self.buttonFocusedTextColor = buttonFocusedTextColor
        self.secondaryButtonBackgroundColor = secondaryButtonBackgroundColor
        self.secondaryButtonFocusedBackgroundColor = secondaryButtonFocusedBackgroundColor
        self.chipBackgroundColor = chipBackgroundColor
        self.chipSelectedBackgroundColor = chipSelectedBackgroundColor
        self.chipFocusedBackgroundColor = chipFocusedBackgroundColor
        self.chipFocusedTextColor = chipFocusedTextColor
        self.shadowColor = shadowColor
        self.previewContainerBackgroundColor = previewContainerBackgroundColor
        self.previewScreenBackgroundColor = previewScreenBackgroundColor
        self.previewOverlayColor = previewOverlayColor
        self.artworkBackdropColor = artworkBackdropColor
        self.dividerColor = dividerColor
        self.transparentColor = transparentColor
        self.successColor = successColor
        self.toastBackgroundColor = toastBackgroundColor
        self.artworkPrimaryTextColor = artworkPrimaryTextColor
        self.artworkSecondaryTextColor = artworkSecondaryTextColor
        self.artworkBadgeBackgroundColor = artworkBadgeBackgroundColor
        self.artworkGlowColor = artworkGlowColor
        self.qrForegroundColor = qrForegroundColor
        self.qrBackgroundColor = qrBackgroundColor
        self.videoBadgeBackgroundColor = videoBadgeBackgroundColor
        self.orderBadgeBackgroundColor = orderBadgeBackgroundColor
        self.warningTextColor = warningTextColor
        self.destructiveBackgroundColor = destructiveBackgroundColor
        self.inputFieldBackgroundColor = inputFieldBackgroundColor
    }

    /// Default dark tvOS cinema theme.
    public static let darkDefault = THLTVTopShelfTheme()

    /// Deep midnight blue theme preset.
    public static let midnightBlue = THLTVTopShelfTheme(
        backgroundColor: UIColor(red: 0.04, green: 0.08, blue: 0.16, alpha: 1.0),
        secondaryBackgroundColor: UIColor(red: 0.07, green: 0.13, blue: 0.24, alpha: 1.0),
        cardBackgroundColor: UIColor(red: 0.10, green: 0.18, blue: 0.32, alpha: 0.96),
        cardFocusedBackgroundColor: UIColor(red: 0.16, green: 0.27, blue: 0.45, alpha: 1.0),
        accentColor: UIColor(red: 0.24, green: 0.72, blue: 1.00, alpha: 1.0),
        buttonBackgroundColor: UIColor(red: 0.24, green: 0.72, blue: 1.00, alpha: 1.0),
        chipBackgroundColor: UIColor(red: 0.09, green: 0.16, blue: 0.29, alpha: 0.92),
        chipSelectedBackgroundColor: UIColor(red: 0.24, green: 0.72, blue: 1.00, alpha: 0.26),
        previewContainerBackgroundColor: UIColor(red: 0.06, green: 0.11, blue: 0.21, alpha: 1.0)
    )

    /// Warm cinema gold theme preset.
    public static let cinemaGold = THLTVTopShelfTheme(
        backgroundColor: UIColor(red: 0.08, green: 0.07, blue: 0.06, alpha: 1.0),
        secondaryBackgroundColor: UIColor(red: 0.14, green: 0.12, blue: 0.10, alpha: 1.0),
        cardBackgroundColor: UIColor(red: 0.18, green: 0.15, blue: 0.12, alpha: 0.96),
        cardFocusedBackgroundColor: UIColor(red: 0.27, green: 0.22, blue: 0.16, alpha: 1.0),
        accentColor: UIColor(red: 0.95, green: 0.72, blue: 0.26, alpha: 1.0),
        accentTextColor: UIColor(red: 0.10, green: 0.08, blue: 0.05, alpha: 1.0),
        buttonBackgroundColor: UIColor(red: 0.95, green: 0.72, blue: 0.26, alpha: 1.0),
        buttonTextColor: UIColor(red: 0.10, green: 0.08, blue: 0.05, alpha: 1.0),
        chipBackgroundColor: UIColor(red: 0.17, green: 0.14, blue: 0.11, alpha: 0.92),
        chipSelectedBackgroundColor: UIColor(red: 0.95, green: 0.72, blue: 0.26, alpha: 0.24),
        previewContainerBackgroundColor: UIColor(red: 0.12, green: 0.10, blue: 0.08, alpha: 1.0)
    )

    /// Convenience builder so host apps can match their brand with minimal arguments.
    public static func custom(
        accentColor: UIColor,
        backgroundColor: UIColor = THLTVTopShelfTheme.darkDefault.backgroundColor,
        cardBackgroundColor: UIColor = THLTVTopShelfTheme.darkDefault.cardBackgroundColor,
        primaryTextColor: UIColor = THLTVTopShelfTheme.darkDefault.primaryTextColor,
        secondaryTextColor: UIColor = THLTVTopShelfTheme.darkDefault.secondaryTextColor
    ) -> THLTVTopShelfTheme {
        THLTVTopShelfTheme(
            backgroundColor: backgroundColor,
            cardBackgroundColor: cardBackgroundColor,
            primaryTextColor: primaryTextColor,
            secondaryTextColor: secondaryTextColor,
            accentColor: accentColor,
            buttonBackgroundColor: accentColor,
            chipSelectedBackgroundColor: accentColor.withAlphaComponent(0.24)
        )
    }

    /// SwiftUI Color bridge for background color.
    public var swiftUIBackgroundColor: Color {
        Color(uiColor: backgroundColor)
    }

    /// SwiftUI Color bridge for accent color.
    public var swiftUIAccentColor: Color {
        Color(uiColor: accentColor)
    }

    /// Centralized gradient color palettes for built-in Top Shelf artwork styles.
    public func artworkGradientColors(for style: THLTVTopShelfArtworkStyle) -> [UIColor] {
        switch style {
        case .auroraCinema:
            return [
                UIColor(red: 0.07, green: 0.14, blue: 0.30, alpha: 1.0),
                UIColor(red: 0.12, green: 0.44, blue: 0.56, alpha: 1.0),
                UIColor(red: 0.22, green: 0.76, blue: 0.68, alpha: 1.0)
            ]
        case .cyberNeon:
            return [
                UIColor(red: 0.14, green: 0.05, blue: 0.28, alpha: 1.0),
                UIColor(red: 0.52, green: 0.10, blue: 0.56, alpha: 1.0),
                UIColor(red: 0.94, green: 0.24, blue: 0.56, alpha: 1.0)
            ]
        case .midnightStar:
            return [
                UIColor(red: 0.04, green: 0.06, blue: 0.15, alpha: 1.0),
                UIColor(red: 0.11, green: 0.17, blue: 0.38, alpha: 1.0),
                UIColor(red: 0.28, green: 0.36, blue: 0.68, alpha: 1.0)
            ]
        case .warmLounge:
            return [
                UIColor(red: 0.24, green: 0.10, blue: 0.08, alpha: 1.0),
                UIColor(red: 0.58, green: 0.24, blue: 0.14, alpha: 1.0),
                UIColor(red: 0.92, green: 0.54, blue: 0.24, alpha: 1.0)
            ]
        case .minimalGeo:
            return [
                UIColor(red: 0.11, green: 0.13, blue: 0.17, alpha: 1.0),
                UIColor(red: 0.20, green: 0.25, blue: 0.32, alpha: 1.0),
                UIColor(red: 0.34, green: 0.41, blue: 0.52, alpha: 1.0)
            ]
        case .arcadePulse:
            return [
                UIColor(red: 0.08, green: 0.08, blue: 0.26, alpha: 1.0),
                UIColor(red: 0.24, green: 0.22, blue: 0.72, alpha: 1.0),
                UIColor(red: 0.14, green: 0.72, blue: 0.95, alpha: 1.0)
            ]
        case .oceanHorizon:
            return [
                UIColor(red: 0.03, green: 0.15, blue: 0.24, alpha: 1.0),
                UIColor(red: 0.07, green: 0.36, blue: 0.52, alpha: 1.0),
                UIColor(red: 0.24, green: 0.68, blue: 0.82, alpha: 1.0)
            ]
        case .goldenStage:
            return [
                UIColor(red: 0.16, green: 0.11, blue: 0.05, alpha: 1.0),
                UIColor(red: 0.46, green: 0.32, blue: 0.12, alpha: 1.0),
                UIColor(red: 0.86, green: 0.66, blue: 0.26, alpha: 1.0)
            ]
        case .emeraldForest:
            return [
                UIColor(red: 0.04, green: 0.16, blue: 0.12, alpha: 1.0),
                UIColor(red: 0.10, green: 0.40, blue: 0.28, alpha: 1.0),
                UIColor(red: 0.26, green: 0.70, blue: 0.46, alpha: 1.0)
            ]
        case .crimsonSpotlight:
            return [
                UIColor(red: 0.20, green: 0.04, blue: 0.08, alpha: 1.0),
                UIColor(red: 0.54, green: 0.10, blue: 0.18, alpha: 1.0),
                UIColor(red: 0.86, green: 0.26, blue: 0.30, alpha: 1.0)
            ]
        case .clockFlip:
            return [
                UIColor(red: 0.07, green: 0.08, blue: 0.12, alpha: 1.0),
                UIColor(red: 0.12, green: 0.15, blue: 0.23, alpha: 1.0),
                UIColor(red: 0.06, green: 0.08, blue: 0.13, alpha: 1.0)
            ]
        case .clockAnalog:
            return [
                UIColor(red: 0.06, green: 0.10, blue: 0.13, alpha: 1.0),
                UIColor(red: 0.11, green: 0.22, blue: 0.25, alpha: 1.0),
                UIColor(red: 0.05, green: 0.08, blue: 0.11, alpha: 1.0)
            ]
        case .clockCyber:
            return [
                UIColor(red: 0.08, green: 0.04, blue: 0.22, alpha: 1.0),
                UIColor(red: 0.26, green: 0.10, blue: 0.50, alpha: 1.0),
                UIColor(red: 0.09, green: 0.28, blue: 0.56, alpha: 1.0)
            ]
        case .clockCalendar:
            return [
                UIColor(red: 0.15, green: 0.11, blue: 0.09, alpha: 1.0),
                UIColor(red: 0.32, green: 0.23, blue: 0.17, alpha: 1.0),
                UIColor(red: 0.14, green: 0.11, blue: 0.10, alpha: 1.0)
            ]
        }
    }
}
