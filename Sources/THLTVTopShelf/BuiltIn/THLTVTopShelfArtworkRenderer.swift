import UIKit
import CoreGraphics

/// Renders crisp vector-based Top Shelf artwork for built-in items using theme palettes.
public final class THLTVTopShelfArtworkRenderer {
    public static let shared = THLTVTopShelfArtworkRenderer()

    private let imageCache = NSCache<NSString, UIImage>()

    public init() {
        imageCache.countLimit = 48
    }

    /// Renders (or returns cached) UIImage for a Top Shelf item at a target size.
    public func renderImage(
        for item: THLTVTopShelfItem,
        size: CGSize,
        theme: THLTVTopShelfTheme
    ) -> UIImage {
        let style = item.artworkStyle ?? .auroraCinema
        let widthInt = max(1, Int(size.width.rounded()))
        let heightInt = max(1, Int(size.height.rounded()))
        let bundleKey = item.bundledImageName ?? "vector"
        let now = Date()
        let timeBucket = style.isClockTheme ? Self.minuteKey(for: now) : "static"
        let cacheKey = "\(item.id)_\(bundleKey)_\(style.rawValue)_\(widthInt)x\(heightInt)_\(timeBucket)_\(item.title)" as NSString

        if let cached = imageCache.object(forKey: cacheKey) {
            return cached
        }

        let targetSize = CGSize(width: CGFloat(widthInt), height: CGFloat(heightInt))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true

        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let image = renderer.image { context in
            if let bundledName = item.bundledImageName,
               let bundledImage = THLTVTopShelfResourceBundle.shared.image(named: bundledName) {
                drawAspectFillImage(bundledImage, in: CGRect(origin: .zero, size: targetSize))
            } else {
                drawArtwork(
                    in: context.cgContext,
                    size: targetSize,
                    item: item,
                    style: style,
                    date: now,
                    theme: theme
                )
            }
        }

        imageCache.setObject(image, forKey: cacheKey)
        return image
    }

    private func drawAspectFillImage(_ image: UIImage, in rect: CGRect) {
        let imageSize = image.size
        guard imageSize.width > 0, imageSize.height > 0 else {
            image.draw(in: rect)
            return
        }
        let widthScale = rect.width / imageSize.width
        let heightScale = rect.height / imageSize.height
        let scale = max(widthScale, heightScale)
        let drawWidth = imageSize.width * scale
        let drawHeight = imageSize.height * scale
        let drawRect = CGRect(
            x: rect.midX - drawWidth * 0.5,
            y: rect.midY - drawHeight * 0.5,
            width: drawWidth,
            height: drawHeight
        )
        image.draw(in: drawRect)
    }

    /// Renders PNG data sized according to the chosen Top Shelf style and card shape.
    public func renderPNGData(
        for item: THLTVTopShelfItem,
        style: THLTVTopShelfStyle,
        imageShape: THLTVTopShelfImageShape,
        theme: THLTVTopShelfTheme
    ) -> Data? {
        let pixelSize = style.recommendedArtworkSize(imageShape: imageShape)
        let image = renderImage(for: item, size: pixelSize, theme: theme)
        return image.pngData()
    }

    /// Renders JPEG data sized according to the chosen Top Shelf style and card shape.
    public func renderJPEGData(
        for item: THLTVTopShelfItem,
        style: THLTVTopShelfStyle,
        imageShape: THLTVTopShelfImageShape,
        theme: THLTVTopShelfTheme,
        compressionQuality: CGFloat = 0.88
    ) -> Data? {
        let pixelSize = style.recommendedArtworkSize(imageShape: imageShape)
        let image = renderImage(for: item, size: pixelSize, theme: theme)
        return image.jpegData(compressionQuality: compressionQuality)
    }

    private static func minuteKey(for date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        return String(format: "%04d%02d%02d_%02d%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0, c.hour ?? 0, c.minute ?? 0)
    }

    /// Clears the in-memory artwork cache.
    public func clearMemoryCache() {
        imageCache.removeAllObjects()
    }

    private func drawArtwork(
        in context: CGContext,
        size: CGSize,
        item: THLTVTopShelfItem,
        style: THLTVTopShelfArtworkStyle,
        date: Date,
        theme: THLTVTopShelfTheme
    ) {
        if style.isClockTheme {
            THLTVTopShelfClockArtworkRenderer.shared.drawClock(
                in: context,
                size: size,
                style: style,
                date: date,
                theme: theme
            )
            return
        }

        let rect = CGRect(origin: .zero, size: size)
        let palette = theme.artworkGradientColors(for: style)
        let cgColors = palette.map(\.cgColor) as CFArray

        if let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: cgColors,
            locations: [0.0, 0.55, 1.0]
        ) {
            context.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: size.width, y: size.height),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }

        drawDecorativeGlows(in: context, size: size, theme: theme)

        drawBottomReadabilityScrim(in: context, size: size, theme: theme)

        let minSide = min(size.width, size.height)
        let padding = max(24.0, minSide * 0.08)

        drawSymbol(
            symbolName: item.symbolName ?? "sparkles.tv.fill",
            in: rect,
            padding: padding,
            minSide: minSide,
            theme: theme
        )
        drawBadge(item.badge, padding: padding, minSide: minSide, theme: theme)
        drawTexts(item: item, size: size, padding: padding, minSide: minSide, theme: theme)
    }

    private func drawDecorativeGlows(
        in context: CGContext,
        size: CGSize,
        theme: THLTVTopShelfTheme
    ) {
        context.saveGState()
        let glowColors = [theme.artworkGlowColor.cgColor, theme.transparentColor.cgColor] as CFArray
        if let radial = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: glowColors,
            locations: [0.0, 1.0]
        ) {
            let primaryCenter = CGPoint(x: size.width * 0.80, y: size.height * 0.24)
            let primaryRadius = max(size.width, size.height) * 0.42
            context.drawRadialGradient(
                radial,
                startCenter: primaryCenter,
                startRadius: 0,
                endCenter: primaryCenter,
                endRadius: primaryRadius,
                options: .drawsAfterEndLocation
            )

            let secondaryCenter = CGPoint(x: size.width * 0.16, y: size.height * 0.82)
            let secondaryRadius = max(size.width, size.height) * 0.34
            context.drawRadialGradient(
                radial,
                startCenter: secondaryCenter,
                startRadius: 0,
                endCenter: secondaryCenter,
                endRadius: secondaryRadius,
                options: .drawsAfterEndLocation
            )
        }
        context.restoreGState()
    }

    private func drawBottomReadabilityScrim(
        in context: CGContext,
        size: CGSize,
        theme: THLTVTopShelfTheme
    ) {
        context.saveGState()
        let scrimColors = [theme.transparentColor.cgColor, theme.previewOverlayColor.cgColor] as CFArray
        if let scrim = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: scrimColors,
            locations: [0.0, 1.0]
        ) {
            context.drawLinearGradient(
                scrim,
                start: CGPoint(x: 0, y: size.height * 0.42),
                end: CGPoint(x: 0, y: size.height),
                options: []
            )
        }
        context.restoreGState()
    }

    private func drawSymbol(
        symbolName: String,
        in rect: CGRect,
        padding: CGFloat,
        minSide: CGFloat,
        theme: THLTVTopShelfTheme
    ) {
        let symbolPointSize = max(36.0, minSide * 0.22)
        let config = UIImage.SymbolConfiguration(pointSize: symbolPointSize, weight: .semibold)
        guard let symbolImage = UIImage(systemName: symbolName, withConfiguration: config)?
            .withTintColor(theme.artworkPrimaryTextColor, renderingMode: .alwaysOriginal) else {
            return
        }

        let iconSize = symbolImage.size
        let origin = CGPoint(
            x: rect.width - padding - iconSize.width,
            y: padding
        )
        symbolImage.draw(in: CGRect(origin: origin, size: iconSize), blendMode: .normal, alpha: 0.90)
    }

    private func drawBadge(
        _ badge: String?,
        padding: CGFloat,
        minSide: CGFloat,
        theme: THLTVTopShelfTheme
    ) {
        guard let badge = badge, !badge.isEmpty else { return }

        let fontSize = max(14.0, minSide * 0.048)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: fontSize, weight: .bold),
            .foregroundColor: theme.artworkPrimaryTextColor
        ]
        let textSize = (badge as NSString).size(withAttributes: attributes)
        let horizontalInset = fontSize * 0.75
        let verticalInset = fontSize * 0.36
        let pillRect = CGRect(
            x: padding,
            y: padding,
            width: textSize.width + horizontalInset * 2,
            height: textSize.height + verticalInset * 2
        )

        let pillPath = UIBezierPath(roundedRect: pillRect, cornerRadius: pillRect.height * 0.5)
        theme.artworkBadgeBackgroundColor.setFill()
        pillPath.fill()

        let textRect = CGRect(
            x: pillRect.minX + horizontalInset,
            y: pillRect.minY + verticalInset,
            width: textSize.width,
            height: textSize.height
        )
        (badge as NSString).draw(in: textRect, withAttributes: attributes)
    }

    private func drawTexts(
        item: THLTVTopShelfItem,
        size: CGSize,
        padding: CGFloat,
        minSide: CGFloat,
        theme: THLTVTopShelfTheme
    ) {
        let titleFontSize = max(22.0, minSide * 0.10)
        let subtitleFontSize = max(14.0, minSide * 0.052)
        let maxTextWidth = size.width - padding * 2

        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byTruncatingTail

        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: titleFontSize, weight: .heavy),
            .foregroundColor: theme.artworkPrimaryTextColor,
            .paragraphStyle: paragraph
        ]
        let subtitleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: subtitleFontSize, weight: .medium),
            .foregroundColor: theme.artworkSecondaryTextColor,
            .paragraphStyle: paragraph
        ]

        let subtitleHeight = subtitleFontSize * 1.45
        let titleHeight = titleFontSize * 1.32
        let spacing = max(6.0, minSide * 0.02)

        let subtitleRect = CGRect(
            x: padding,
            y: size.height - padding - subtitleHeight,
            width: maxTextWidth,
            height: subtitleHeight
        )
        let titleRect = CGRect(
            x: padding,
            y: subtitleRect.minY - spacing - titleHeight,
            width: maxTextWidth,
            height: titleHeight
        )

        (item.title as NSString).draw(in: titleRect, withAttributes: titleAttributes)
        (item.subtitle as NSString).draw(in: subtitleRect, withAttributes: subtitleAttributes)
    }
}
