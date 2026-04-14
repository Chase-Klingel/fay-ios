//
//  KeychainHelper.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation
import Security

/// A minimal Keychain wrapper for persisting the JWT token.
struct KeychainHelper: Sendable {

    private let service: String
    private let account: String

    /// Creates a helper scoped to a specific service + account pair.
    ///
    /// - Parameters:
    ///   - service: Typically the bundle identifier (reverse-DNS). Defaults to `"com.chaseklingel.fay"`.
    ///   - account: A label for the credential, e.g. `"authToken"`.
    init(service: String = "com.chaseklingel.fay", account: String = "authToken") {
        self.service = service
        self.account = account
    }

    // MARK: - Public API

    /// Writes a string value to the Keychain, overwriting any existing entry.
    @discardableResult
    func save(_ value: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }

        delete()

        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecValueData: data,
            kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }

    /// Reads the stored string value, returning `nil` if not found.
    func read() -> String? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8)
        else { return nil }

        return string
    }

    /// Removes the stored value, if any.
    @discardableResult
    func delete() -> Bool {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ]
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}
