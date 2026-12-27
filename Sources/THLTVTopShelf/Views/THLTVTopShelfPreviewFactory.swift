import UIKit

/// Helper factory building framed preview cards, action chips, and video URLs
/// for `THLTVTopShelfCarouselPreviewView`.
final class THLTVTopShelfPreviewFactory {
    private let theme: THLTVTopShelfTheme

    init(theme: THLTVTopShelfTheme) {
        self.theme = theme
    }

    func sectionedCardSize(for shape: THLTVTopShelfImageShape) -> CGSize {
        switch shape {
        case .hdtv: return CGSize(width: 212, height: 118)
        case .poster: return CGSize(width: 82, height: 122)
        case .square: return CGSize(width: 120, height: 120)
        }
    }

    func makeFramedCard(cornerRadius: CGFloat, highlighted: Bool) -> UIView {
        let box = UIView()
        box.translatesAutoresizingMaskIntoConstraints = false
        box.backgroundColor = theme.cardBackgroundColor
        box.layer.cornerRadius = cornerRadius
        box.layer.cornerCurve = .continuous
        box.layer.borderWidth = highlighted ? 2.5 : 1.0
        box.layer.borderColor = (highlighted ? theme.focusedBorderColor : theme.borderColor).cgColor
        box.clipsToBounds = true

        let imgView = UIImageView()
        imgView.translatesAutoresizingMaskIntoConstraints = false
        imgView.contentMode = .scaleAspectFill
        imgView.clipsToBounds = true
        box.addSubview(imgView)
        NSLayoutConstraint.activate([
            imgView.topAnchor.constraint(equalTo: box.topAnchor),
            imgView.bottomAnchor.constraint(equalTo: box.bottomAnchor),
            imgView.leadingAnchor.constraint(equalTo: box.leadingAnchor),
            imgView.trailingAnchor.constraint(equalTo: box.trailingAnchor)
        ])
        return box
    }

    func makeMiniActionChip(title: String, primary: Bool) -> UIView {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = title
        label.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        label.textColor = primary ? theme.buttonFocusedTextColor : theme.artworkPrimaryTextColor

        let chip = UIView()
        chip.translatesAutoresizingMaskIntoConstraints = false
        chip.backgroundColor = primary ? theme.buttonFocusedBackgroundColor : theme.chipBackgroundColor
        chip.layer.cornerRadius = 14
        chip.layer.cornerCurve = .continuous
        chip.layer.borderWidth = 1
        chip.layer.borderColor = theme.borderColor.cgColor
        chip.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: chip.topAnchor, constant: 6),
            label.bottomAnchor.constraint(equalTo: chip.bottomAnchor, constant: -6),
            label.leadingAnchor.constraint(equalTo: chip.leadingAnchor, constant: 14),
            label.trailingAnchor.constraint(equalTo: chip.trailingAnchor, constant: -14)
        ])
        return chip
    }

    func resolvedVideoURL(
        for item: THLTVTopShelfItem,
        customResolver: ((THLTVTopShelfItem) -> URL?)?
    ) -> URL? {
        if let customURL = customResolver?(item) {
            return customURL
        }
        if let bundled = item.bundledVideoName, !bundled.isEmpty,
           let url = THLTVTopShelfResourceBundle.shared.videoURL(named: bundled) {
            return url
        }
        if let raw = item.videoURLString?.trimmingCharacters(in: .whitespacesAndNewlines),
           !raw.isEmpty,
           let url = URL(string: raw) {
            return url
        }
        return nil
    }
}
