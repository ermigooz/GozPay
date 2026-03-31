//
//  KeychainService.swift
//  GozPay
//
//  Secure credential storage using iOS Keychain
//

import Foundation
import Security

final class KeychainService {
    static let shared = KeychainService()
    
    private let serviceName = "com.goozam.airx"
    
    private init() {}
    
    // MARK: - Save
    
    func save(_ data: Data, forKey key: String) -> Bool {
        delete(forKey: key)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    func save(_ string: String, forKey key: String) -> Bool {
        guard let data = string.data(using: .utf8) else { return false }
        return save(data, forKey: key)
    }
    
    // MARK: - Read
    
    func read(forKey key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }
    
    func readString(forKey key: String) -> String? {
        guard let data = read(forKey: key) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    // MARK: - Delete
    
    @discardableResult
    func delete(forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
    
    // MARK: - Keys
    
    enum Keys {
        static let authToken = "auth_token"
        static let refreshToken = "refresh_token"
        static let appPIN = "app_pin"
        static let biometricEnabled = "biometric_enabled"
        static let userSession = "user_session"
    }
    
    // MARK: - Token Management
    
    var authToken: String? {
        get { readString(forKey: Keys.authToken) }
        set {
            if let value = newValue {
                save(value, forKey: Keys.authToken)
            } else {
                delete(forKey: Keys.authToken)
            }
        }
    }
    
    var refreshToken: String? {
        get { readString(forKey: Keys.refreshToken) }
        set {
            if let value = newValue {
                save(value, forKey: Keys.refreshToken)
            } else {
                delete(forKey: Keys.refreshToken)
            }
        }
    }
    
    // MARK: - PIN Management
    
    var storedPIN: String? {
        get { readString(forKey: Keys.appPIN) }
        set {
            if let value = newValue {
                save(value, forKey: Keys.appPIN)
            } else {
                delete(forKey: Keys.appPIN)
            }
        }
    }
    
    var hasPIN: Bool {
        storedPIN != nil
    }
    
    func verifyPIN(_ pin: String) -> Bool {
        storedPIN == pin
    }
    
    // MARK: - Biometric
    
    var isBiometricEnabled: Bool {
        get { readString(forKey: Keys.biometricEnabled) == "true" }
        set { save(newValue ? "true" : "false", forKey: Keys.biometricEnabled) }
    }
    
    // MARK: - Clear All
    
    func clearAll() {
        delete(forKey: Keys.authToken)
        delete(forKey: Keys.refreshToken)
        delete(forKey: Keys.appPIN)
        delete(forKey: Keys.biometricEnabled)
        delete(forKey: Keys.userSession)
    }
}
