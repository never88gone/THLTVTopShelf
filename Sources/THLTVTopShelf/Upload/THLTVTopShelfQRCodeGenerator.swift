import CoreImage
import UIKit

/// Generates crisp QR code images using theme-driven colors.
public enum THLTVTopShelfQRCodeGenerator {
    /// Generates a QR code UIImage encoding the given text, colored by `theme`.
    public static func makeImage(
        for text: String,
        size: CGFloat,
        theme: THLTVTopShelfTheme
    ) -> UIImage? {
        guard let data = text.data(using: .utf8),
              let filter = CIFilter(name: "CIQRCodeGenerator") else {
            return nil
        }
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")

        guard let outputImage = filter.outputImage else { return nil }
        let colorFilter = CIFilter(name: "CIFalseColor")
        colorFilter?.setValue(outputImage, forKey: kCIInputImageKey)
        colorFilter?.setValue(CIColor(color: theme.qrForegroundColor), forKey: "inputColor0")
        colorFilter?.setValue(CIColor(color: theme.qrBackgroundColor), forKey: "inputColor1")

        let tinted = colorFilter?.outputImage ?? outputImage
        let extent = tinted.extent
        guard extent.width > 0, extent.height > 0 else { return nil }
        let scaleX = size / extent.width
        let scaleY = size / extent.height
        let scaled = tinted.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))

        let context = CIContext()
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }
}
