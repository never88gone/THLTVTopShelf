import THLTVTopShelf

/// Top Shelf Extension ContentProvider powered directly by THLTVTopShelf.
final class ContentProvider: THLTVTopShelfContentProvider {
    override var keychainAccessGroup: String? {
        "876385K952.com.never88gone.thltopshelf.shared"
    }

    override var appDisplayName: String? {
        "糖葫芦TopShelf"
    }

    override var urlScheme: String? {
        "thltopshelf"
    }
}
