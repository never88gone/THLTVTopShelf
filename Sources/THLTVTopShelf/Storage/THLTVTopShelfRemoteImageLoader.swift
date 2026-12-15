import UIKit

/// Lightweight asynchronous image loader with memory caching for custom remote or local item URLs.
public final class THLTVTopShelfRemoteImageLoader {
    public static let shared = THLTVTopShelfRemoteImageLoader()

    private let cache = NSCache<NSString, UIImage>()
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
        self.cache.countLimit = 64
    }

    /// Loads an image from a local file URL or remote HTTP(S) URL and invokes completion on the main actor.
    @discardableResult
    public func loadImage(
        from urlString: String,
        completion: @escaping @MainActor (UIImage?) -> Void
    ) -> URLSessionDataTask? {
        let key = urlString as NSString
        if let cached = cache.object(forKey: key) {
            Task { @MainActor in
                completion(cached)
            }
            return nil
        }

        guard let url = URL(string: urlString) else {
            Task { @MainActor in
                completion(nil)
            }
            return nil
        }

        if url.isFileURL {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                let image = UIImage(contentsOfFile: url.path)
                if let image = image {
                    self?.cache.setObject(image, forKey: key)
                }
                Task { @MainActor in
                    completion(image)
                }
            }
            return nil
        }

        let task = session.dataTask(with: url) { [weak self] data, _, _ in
            let image = data.flatMap { UIImage(data: $0) }
            if let image = image {
                self?.cache.setObject(image, forKey: key)
            }
            Task { @MainActor in
                completion(image)
            }
        }
        task.resume()
        return task
    }
}
