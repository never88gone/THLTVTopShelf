import UIKit

/// Resolves bundled Top Shelf image resources across both Swift Package Manager and CocoaPods.
public final class THLTVTopShelfResourceBundle {
    public static let shared = THLTVTopShelfResourceBundle()

    private let bundle: Bundle

    public init() {
        #if SWIFT_PACKAGE
        self.bundle = Bundle.module
        #else
        let frameworkBundle = Bundle(for: THLTVTopShelfResourceBundle.self)
        if let resourceBundleURL = frameworkBundle.url(
            forResource: "THLTVTopShelfResources",
            withExtension: "bundle"
        ), let resourceBundle = Bundle(url: resourceBundleURL) {
            self.bundle = resourceBundle
        } else {
            self.bundle = frameworkBundle
        }
        #endif
    }

    /// Resolves the local file URL for a bundled image file name (e.g., "ts_thldance.jpg").
    public func imageURL(named fileName: String) -> URL? {
        let nsName = fileName as NSString
        let ext = nsName.pathExtension.isEmpty ? nil : nsName.pathExtension
        let baseName = nsName.deletingPathExtension

        if let url = bundle.url(forResource: baseName, withExtension: ext, subdirectory: "TopShelfImages") {
            return url
        }
        if let url = bundle.url(forResource: baseName, withExtension: ext) {
            return url
        }
        return Bundle.main.url(forResource: baseName, withExtension: ext)
    }

    /// Resolves the local file URL for a bundled video file name (e.g., "ts_sample_video.mp4").
    public func videoURL(named fileName: String) -> URL? {
        let nsName = fileName as NSString
        let ext = nsName.pathExtension.isEmpty ? nil : nsName.pathExtension
        let baseName = nsName.deletingPathExtension

        if let url = bundle.url(forResource: baseName, withExtension: ext, subdirectory: "TopShelfVideos") {
            return url
        }
        if let url = bundle.url(forResource: baseName, withExtension: ext) {
            return url
        }
        return Bundle.main.url(forResource: baseName, withExtension: ext)
    }

    /// Loads a bundled UIImage from the framework resource bundle.
    public func image(named fileName: String) -> UIImage? {
        guard let url = imageURL(named: fileName) else {
            return nil
        }
        return UIImage(contentsOfFile: url.path)
    }
}
