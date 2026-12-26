import UIKit

/// ROG-inspired ambient gaming backdrop featuring obsidian carbon base, top crimson energy glow,
/// diagonal cyber slash lines, and subtle HUD hairline accents driven solely by `THLTVTopShelfTheme`.
public final class THLTVROGBackdropView: UIView {
    private let theme: THLTVTopShelfTheme
    private let topGlowLayer = CAGradientLayer()
    private let sideGlowLayer = CAGradientLayer()
    private let slashLinesLayer = CAShapeLayer()
    private let accentSlashLayer = CAShapeLayer()

    public init(theme: THLTVTopShelfTheme) {
        self.theme = theme
        super.init(frame: .zero)
        setupLayers()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        topGlowLayer.frame = CGRect(x: 0, y: 0, width: bounds.width, height: min(520, bounds.height * 0.55))
        sideGlowLayer.frame = bounds
        updateSlashGeometry()
    }

    private func setupLayers() {
        translatesAutoresizingMaskIntoConstraints = false
        isUserInteractionEnabled = false
        backgroundColor = theme.backgroundColor

        topGlowLayer.type = .radial
        topGlowLayer.startPoint = CGPoint(x: 0.14, y: 0.0)
        topGlowLayer.endPoint = CGPoint(x: 0.82, y: 0.95)
        topGlowLayer.colors = [
            theme.accentGlowColor.cgColor,
            theme.accentGlowColor.withAlphaComponent(0.06).cgColor,
            theme.transparentColor.cgColor
        ]

        sideGlowLayer.type = .radial
        sideGlowLayer.startPoint = CGPoint(x: 0.94, y: 0.16)
        sideGlowLayer.endPoint = CGPoint(x: 0.35, y: 0.88)
        sideGlowLayer.colors = [
            theme.accentGlowColor.withAlphaComponent(0.12).cgColor,
            theme.transparentColor.cgColor
        ]

        slashLinesLayer.strokeColor = theme.gridLineColor.cgColor
        slashLinesLayer.fillColor = theme.transparentColor.cgColor
        slashLinesLayer.lineWidth = 1.2

        accentSlashLayer.strokeColor = theme.accentColor.withAlphaComponent(0.32).cgColor
        accentSlashLayer.fillColor = theme.transparentColor.cgColor
        accentSlashLayer.lineWidth = 1.5

        layer.addSublayer(topGlowLayer)
        layer.addSublayer(sideGlowLayer)
        layer.addSublayer(slashLinesLayer)
        layer.addSublayer(accentSlashLayer)
    }

    private func updateSlashGeometry() {
        guard bounds.width > 0, bounds.height > 0 else {
            slashLinesLayer.path = nil
            accentSlashLayer.path = nil
            return
        }
        let path = UIBezierPath()
        let w = bounds.width
        let h = bounds.height

        // Subtle ROG-style 45-degree diagonal cyber slashes on top-right edge
        for idx in 0..<5 {
            let offset = CGFloat(idx) * 32.0
            let startX = w - 450 + offset
            path.move(to: CGPoint(x: startX, y: 0))
            path.addLine(to: CGPoint(x: startX + 280, y: 280))
        }

        // Bottom tactical frame corners
        path.move(to: CGPoint(x: 60, y: h - 30))
        path.addLine(to: CGPoint(x: 340, y: h - 30))
        path.move(to: CGPoint(x: w - 340, y: h - 30))
        path.addLine(to: CGPoint(x: w - 60, y: h - 30))
        slashLinesLayer.path = path.cgPath

        let accentPath = UIBezierPath()
        accentPath.move(to: CGPoint(x: w - 450, y: 0))
        accentPath.addLine(to: CGPoint(x: w - 250, y: 200))
        accentSlashLayer.path = accentPath.cgPath
    }
}
