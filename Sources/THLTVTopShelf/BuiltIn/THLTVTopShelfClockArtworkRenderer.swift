import UIKit
import CoreGraphics

/// Dynamically renders refined, wallpaper-backed clock themes using the current system date/time.
public final class THLTVTopShelfClockArtworkRenderer {
    public static let shared = THLTVTopShelfClockArtworkRenderer()

    public init() {}

    /// Draws a live date/time clock composition over high-craft photographic or liquid-glass backdrops.
    public func drawClock(
        in context: CGContext,
        size: CGSize,
        style: THLTVTopShelfArtworkStyle,
        date: Date,
        theme: THLTVTopShelfTheme
    ) {
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second, .weekday], from: date)
        let hour = components.hour ?? 10
        let minute = components.minute ?? 10
        let second = components.second ?? 0
        let month = components.month ?? 12
        let day = components.day ?? 19
        let weekdayIndex = max(1, min(7, components.weekday ?? 1))
        let weekdays = ["星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六"]
        let shortWeekdays = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
        let shortMonths = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
        let weekdayText = weekdays[weekdayIndex - 1]
        let shortWeekday = shortWeekdays[weekdayIndex - 1]
        let shortMonth = shortMonths[max(0, min(11, month - 1))]

        let hourText = String(format: "%02d", hour)
        let minuteText = String(format: "%02d", minute)
        let dateLine = "\(month)月\(day)日 · \(weekdayText)"

        switch style {
        case .clockCyber:
            drawBackdrop(named: "clock_bg_aurora.jpg", in: size)
            drawAuroraLockScreenClock(
                in: context,
                size: size,
                timeText: "\(hourText):\(minuteText)",
                dateLine: "\(weekdayText) · \(month)月\(day)日",
                theme: theme
            )
        case .clockCalendar:
            drawBackdrop(named: "clock_bg_sunlight.jpg", in: size)
            drawArchitecturalSunlightClock(
                in: context,
                size: size,
                timeText: "\(hourText):\(minuteText)",
                englishDate: "\(shortWeekday) · \(shortMonth) \(day)",
                chineseDate: dateLine,
                theme: theme
            )
        case .clockFlip:
            drawBackdrop(named: "clock_bg_obsidian.jpg", in: size)
            drawSmokedGlassFlipClock(
                in: context,
                size: size,
                hourText: hourText,
                minuteText: minuteText,
                dateLine: dateLine,
                theme: theme
            )
        case .clockAnalog:
            drawBackdrop(named: "clock_bg_amber_glass.jpg", in: size)
            drawLiquidGlassBauhausWatch(
                in: context,
                size: size,
                hour: hour,
                minute: minute,
                second: second,
                timeText: "\(hourText):\(minuteText)",
                dateLine: dateLine,
                shortTag: "\(shortMonth) \(day) · \(shortWeekday)",
                theme: theme
            )
        default:
            break
        }
    }

    private func drawBackdrop(named imageName: String, in size: CGSize) {
        guard let img = THLTVTopShelfResourceBundle.shared.image(named: imageName) else { return }
        let rect = CGRect(origin: .zero, size: size)
        let imgSize = img.size
        guard imgSize.width > 0, imgSize.height > 0 else {
            img.draw(in: rect)
            return
        }
        let scale = max(rect.width / imgSize.width, rect.height / imgSize.height)
        let drawW = imgSize.width * scale
        let drawH = imgSize.height * scale
        let drawRect = CGRect(
            x: rect.midX - drawW * 0.5,
            y: rect.midY - drawH * 0.5,
            width: drawW,
            height: drawH
        )
        img.draw(in: drawRect)
    }

    private func drawAuroraLockScreenClock(
        in context: CGContext,
        size: CGSize,
        timeText: String,
        dateLine: String,
        theme: THLTVTopShelfTheme
    ) {
        let minSide = min(size.width, size.height)

        context.saveGState()
        context.setShadow(offset: CGSize(width: 0, height: minSide * 0.015), blur: minSide * 0.06, color: theme.shadowColor.cgColor)
        drawText(
            dateLine,
            font: UIFont.systemFont(ofSize: max(13, minSide * 0.062), weight: .medium),
            color: theme.artworkPrimaryTextColor.withAlphaComponent(0.76),
            kern: 2.0,
            centerY: size.height * 0.25,
            width: size.width * 0.84,
            centerX: size.width * 0.5
        )
        drawText(
            timeText,
            font: UIFont.monospacedDigitSystemFont(ofSize: minSide * 0.44, weight: .light),
            color: theme.artworkPrimaryTextColor.withAlphaComponent(0.92),
            kern: 2.0,
            centerY: size.height * 0.45,
            width: size.width * 0.88,
            centerX: size.width * 0.5
        )
        context.restoreGState()
    }

    private func drawArchitecturalSunlightClock(
        in context: CGContext,
        size: CGSize,
        timeText: String,
        englishDate: String,
        chineseDate: String,
        theme: THLTVTopShelfTheme
    ) {
        let minSide = min(size.width, size.height)
        let inkColor = theme.previewScreenBackgroundColor.withAlphaComponent(0.78)
        let mutedInk = theme.previewScreenBackgroundColor.withAlphaComponent(0.56)
        let textCenterX = size.width * 0.54
        let textWidth = size.width * 0.74
        let clockSize = min(minSide * 0.38, size.width * 0.16)

        drawText(
            englishDate,
            font: UIFont.systemFont(ofSize: max(12, minSide * 0.052), weight: .semibold),
            color: mutedInk,
            kern: 3.5,
            alignment: .right,
            centerY: size.height * 0.30,
            width: textWidth,
            centerX: textCenterX
        )
        drawText(
            timeText,
            font: UIFont.monospacedDigitSystemFont(ofSize: clockSize, weight: .light),
            color: inkColor,
            kern: 1.5,
            alignment: .right,
            centerY: size.height * 0.50,
            width: textWidth,
            centerX: textCenterX
        )
        drawText(
            chineseDate,
            font: UIFont.systemFont(ofSize: max(13, minSide * 0.058), weight: .medium),
            color: mutedInk,
            kern: 1.5,
            alignment: .right,
            centerY: size.height * 0.70,
            width: textWidth,
            centerX: textCenterX
        )
    }

    private func drawSmokedGlassFlipClock(
        in context: CGContext,
        size: CGSize,
        hourText: String,
        minuteText: String,
        dateLine: String,
        theme: THLTVTopShelfTheme
    ) {
        let minSide = min(size.width, size.height)
        let cardH = minSide * 0.58
        let cardW = min(size.width * 0.23, cardH * 1.06)
        let gap = minSide * 0.045
        let totalW = cardW * 2 + gap
        let startX = (size.width - totalW) * 0.5
        let cardY = size.height * 0.54 - cardH * 0.5

        drawText(
            dateLine,
            font: UIFont.systemFont(ofSize: max(12, minSide * 0.055), weight: .medium),
            color: theme.artworkSecondaryTextColor.withAlphaComponent(0.75),
            kern: 2.0,
            centerY: cardY - minSide * 0.10,
            width: size.width * 0.80,
            centerX: size.width * 0.5
        )

        let digitFont = UIFont.monospacedDigitSystemFont(ofSize: cardH * 0.58, weight: .light)

        for (index, digit) in [hourText, minuteText].enumerated() {
            let x = startX + CGFloat(index) * (cardW + gap)
            let rect = CGRect(x: x, y: cardY, width: cardW, height: cardH)
            let radius = cardH * 0.14

            context.saveGState()
            context.setShadow(offset: CGSize(width: 0, height: minSide * 0.02), blur: minSide * 0.06, color: theme.shadowColor.cgColor)
            let glassPath = UIBezierPath(roundedRect: rect, cornerRadius: radius)
            theme.previewOverlayColor.withAlphaComponent(0.76).setFill()
            glassPath.fill()
            context.restoreGState()

            theme.artworkPrimaryTextColor.withAlphaComponent(0.20).setStroke()
            glassPath.lineWidth = max(1.0, minSide * 0.003)
            glassPath.stroke()

            let topRect = CGRect(x: rect.minX + 1, y: rect.minY + 1, width: rect.width - 2, height: rect.height * 0.5 - 1)
            let topPath = UIBezierPath(
                roundedRect: topRect,
                byRoundingCorners: [.topLeft, .topRight],
                cornerRadii: CGSize(width: max(4, radius - 1), height: max(4, radius - 1))
            )
            theme.artworkGlowColor.withAlphaComponent(0.06).setFill()
            topPath.fill()

            context.saveGState()
            context.setShadow(offset: .zero, blur: minSide * 0.04, color: theme.warningTextColor.withAlphaComponent(0.26).cgColor)
            drawText(
                digit,
                font: digitFont,
                color: theme.artworkPrimaryTextColor.withAlphaComponent(0.95),
                kern: -1.0,
                centerY: rect.midY,
                width: rect.width,
                centerX: rect.midX
            )
            context.restoreGState()

            let splitY = rect.midY
            context.saveGState()
            theme.previewScreenBackgroundColor.withAlphaComponent(0.85).setStroke()
            context.setLineWidth(max(1.5, minSide * 0.006))
            context.move(to: CGPoint(x: rect.minX + 2, y: splitY))
            context.addLine(to: CGPoint(x: rect.maxX - 2, y: splitY))
            context.strokePath()
            context.restoreGState()
        }
    }

    private func drawLiquidGlassBauhausWatch(
        in context: CGContext,
        size: CGSize,
        hour: Int,
        minute: Int,
        second: Int,
        timeText: String,
        dateLine: String,
        shortTag: String,
        theme: THLTVTopShelfTheme
    ) {
        let minSide = min(size.width, size.height)
        let dialRadius = minSide * 0.34
        let dialCenter = CGPoint(x: size.width * 0.34, y: size.height * 0.48)

        let outerRim = UIBezierPath(
            ovalIn: CGRect(
                x: dialCenter.x - dialRadius,
                y: dialCenter.y - dialRadius,
                width: dialRadius * 2,
                height: dialRadius * 2
            )
        )
        theme.previewOverlayColor.withAlphaComponent(0.68).setFill()
        outerRim.fill()
        theme.artworkPrimaryTextColor.withAlphaComponent(0.25).setStroke()
        outerRim.lineWidth = max(1.2, minSide * 0.004)
        outerRim.stroke()

        for tick in 0..<60 {
            let angle = CGFloat(tick) * (.pi / 30.0) - (.pi / 2.0)
            let isCardinal = (tick % 15 == 0)
            let isHour = (tick % 5 == 0)
            let inner = dialRadius * (isCardinal ? 0.79 : (isHour ? 0.83 : 0.88))
            let outer = dialRadius * 0.91
            let p1 = CGPoint(x: dialCenter.x + cos(angle) * inner, y: dialCenter.y + sin(angle) * inner)
            let p2 = CGPoint(x: dialCenter.x + cos(angle) * outer, y: dialCenter.y + sin(angle) * outer)
            context.saveGState()
            let stroke = theme.artworkPrimaryTextColor.withAlphaComponent(isCardinal ? 0.92 : (isHour ? 0.65 : 0.25))
            stroke.setStroke()
            context.setLineWidth(max(1.0, minSide * (isCardinal ? 0.008 : (isHour ? 0.005 : 0.0025))))
            context.setLineCap(.round)
            context.move(to: p1)
            context.addLine(to: p2)
            context.strokePath()
            context.restoreGState()
        }

        let hourAngle = (CGFloat(hour % 12) + CGFloat(minute) / 60.0) * (.pi / 6.0) - (.pi / 2.0)
        let minuteAngle = (CGFloat(minute) + CGFloat(second) / 60.0) * (.pi / 30.0) - (.pi / 2.0)
        let secondAngle = CGFloat(second) * (.pi / 30.0) - (.pi / 2.0)

        drawLineHand(in: context, center: dialCenter, angle: hourAngle, backLen: dialRadius * 0.12, frontLen: dialRadius * 0.52, width: max(3.0, minSide * 0.013), color: theme.artworkPrimaryTextColor)
        drawLineHand(in: context, center: dialCenter, angle: minuteAngle, backLen: dialRadius * 0.14, frontLen: dialRadius * 0.76, width: max(2.2, minSide * 0.008), color: theme.warningTextColor)
        drawLineHand(in: context, center: dialCenter, angle: secondAngle, backLen: dialRadius * 0.18, frontLen: dialRadius * 0.84, width: max(1.2, minSide * 0.004), color: theme.destructiveBackgroundColor)

        let capR = max(4.0, dialRadius * 0.045)
        let capPath = UIBezierPath(ovalIn: CGRect(x: dialCenter.x - capR, y: dialCenter.y - capR, width: capR * 2, height: capR * 2))
        theme.destructiveBackgroundColor.setFill()
        capPath.fill()

        let rightCenterX = size.width * 0.67
        let rightWidth = size.width * 0.40
        context.saveGState()
        context.setShadow(offset: CGSize(width: 0, height: minSide * 0.01), blur: minSide * 0.05, color: theme.shadowColor.cgColor)
        drawText(
            shortTag,
            font: UIFont.systemFont(ofSize: max(11, minSide * 0.046), weight: .semibold),
            color: theme.warningTextColor.withAlphaComponent(0.90),
            kern: 2.5,
            centerY: size.height * 0.30,
            width: rightWidth,
            centerX: rightCenterX
        )
        drawText(
            timeText,
            font: UIFont.monospacedDigitSystemFont(ofSize: minSide * 0.27, weight: .light),
            color: theme.artworkPrimaryTextColor.withAlphaComponent(0.95),
            kern: 1.0,
            centerY: size.height * 0.48,
            width: rightWidth,
            centerX: rightCenterX
        )
        drawText(
            dateLine,
            font: UIFont.systemFont(ofSize: max(12, minSide * 0.055), weight: .medium),
            color: theme.artworkSecondaryTextColor.withAlphaComponent(0.82),
            kern: 1.0,
            centerY: size.height * 0.66,
            width: rightWidth,
            centerX: rightCenterX
        )
        context.restoreGState()
    }

    private func drawLineHand(
        in context: CGContext,
        center: CGPoint,
        angle: CGFloat,
        backLen: CGFloat,
        frontLen: CGFloat,
        width: CGFloat,
        color: UIColor
    ) {
        context.saveGState()
        color.setStroke()
        context.setLineWidth(width)
        context.setLineCap(.round)
        context.move(to: CGPoint(x: center.x - cos(angle) * backLen, y: center.y - sin(angle) * backLen))
        context.addLine(to: CGPoint(x: center.x + cos(angle) * frontLen, y: center.y + sin(angle) * frontLen))
        context.strokePath()
        context.restoreGState()
    }

    private func drawText(
        _ text: String,
        font: UIFont,
        color: UIColor,
        kern: CGFloat,
        alignment: NSTextAlignment = .center,
        centerY: CGFloat,
        width: CGFloat,
        centerX: CGFloat
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakMode = .byTruncatingTail
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .kern: kern,
            .paragraphStyle: paragraph
        ]
        let measured = (text as NSString).size(withAttributes: attrs)
        let rect = CGRect(
            x: centerX - width * 0.5,
            y: centerY - measured.height * 0.5,
            width: width,
            height: measured.height + 4
        )
        (text as NSString).draw(in: rect, withAttributes: attrs)
    }
}
