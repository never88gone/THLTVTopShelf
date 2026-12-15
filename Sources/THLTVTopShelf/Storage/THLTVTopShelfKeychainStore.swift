import Foundation
import Security

/// Lightweight Keychain store enabling cross-process Top Shelf config sharing
/// between a host tvOS app and its Top Shelf Extension via a shared Keychain Access Group.
public final class THLTVTopShelfKeychainStore {
    private let service: String
    private let accessGroup: String?

    public init(
        service: String = "com.thl.tvtopshelf.keychain",
        accessGroup: String? = nil
    ) {
        self.service = service
        self.accessGroup = accessGroup
    }

    /// Saves raw JSON data under the given key in the shared Keychain.
    @discardableResult
    public func saveData(_ data: Data, forKey key: String) -> Bool {
        var query = baseQuery(forKey: key)
        SecItemDelete(query as CFDictionary)

        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    /// Loads raw JSON data for the given key from the shared Keychain.
    public func loadData(forKey key: String) -> Data? {
        var query = baseQuery(forKey: key)
        query[kSecReturnData as String] = kCFBooleanTrue
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else {
            return nil
        }
        return result as? Data
    }

    /// Deletes stored data for the given key from the shared Keychain.
    public func deleteData(forKey key: String) {
        let query = baseQuery(forKey: key)
        SecItemDelete(query as CFDictionary)
    }

    private func baseQuery(forKey key: String) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        if let accessGroup = accessGroup, !accessGroup.isEmpty {
            query[kSecAttrAccessGroup as String] = accessGroup
        }
        return query
    }
}
