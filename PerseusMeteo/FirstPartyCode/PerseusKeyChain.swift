//
//  PerseusDataDefender.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7532.
//
//  Copyright © 7532 - 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7532 - 7535 PerseusRealDeal
//
//  The year starts from the creation of the World in the Star temple, a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//
//  Special thanks for the Keychain API tutorial goes to Lorenzo Boaro.
//  https://www.kodeco.com/9240-keychain-services-api-tutorial-for-passwords-in-swift
//

import Foundation
import Security

// MARK: - KeychainQueryable Protocol

public protocol KeychainQueryable {
    var keychainQuery: [String: Any] { get } // To remove, update, or add a secret
    var keychainLoadQuery: [String: Any] { get } // To load a secret
}

// MARK: - DataDefenderError Enum

public enum PerseusKeyChainError: Error, CustomStringConvertible {

    case noData
    case string2DataError
    case unhandledError(from: OSStatus)

    public var description: String {
        switch self {
        case .noData:
            return "Nothing of data required is found"
        case .string2DataError:
            return "Getting data of string went wrong"
        case .unhandledError( _:):
            return "The query is rejected for some reasons"
        }
    }

    public var logText: String {
        return "[\(type(of: self))] \(self)"
    }
}

// MARK: - SecretCredentials Struct

public struct SecretCredentials {

    let dataSecured: String // Secured note

    let service: String // Name field in Keychain app.
    let account: String // Account field in Keychain app.
    let description: String // Kind field in Keychain app.

    init(secret: String = "",
         service: String = "Weather",
         account: String = "Snowman",
         description: String = "Personal Weather Service") {

        self.dataSecured = secret

        self.service = service
        self.account = account
        self.description = description
    }
}

// MARK: - KeyChain Query

extension SecretCredentials: KeychainQueryable {

    public var keychainQuery: [String: Any] {

        var query: [String: Any] = [:]

        query[String(kSecClass)] = kSecClassGenericPassword
        query[String(kSecAttrService)] = service
        query[String(kSecAttrAccount)] = account
        query[String(kSecAttrDescription)] = description

        return query
    }

    public var keychainLoadQuery: [String: Any] {

        var query: [String: Any] = [:]

        query[String(kSecClass)] = kSecClassGenericPassword
        query[String(kSecAttrService)] = service
        query[String(kSecAttrAccount)] = account
        query[String(kSecAttrDescription)] = description

        query[String(kSecMatchLimit)] = kSecMatchLimitOne
        query[String(kSecReturnAttributes)] = kCFBooleanTrue
        query[String(kSecReturnData)] = kCFBooleanTrue

        return query
    }
}

// MARK: - KeyChain Save and Remove (PerseusDataDefender)

final class PerseusDataDefender: NSObject {

    public static let shared: PerseusDataDefender = { return PerseusDataDefender() }()

    private override init() {
        super.init()
    }

    public func save(_ secret: SecretCredentials) throws {

        // Get data of note
        guard let secretData = secret.dataSecured.data(using: .utf8)
        else {
            let error = PerseusKeyChainError.string2DataError
            log.text(error.logText, .error)

            throw error
        }

        // Get keychain query
        var query = secret.keychainQuery

        // Try to find a copy of data in keychain
        var status = SecItemCopyMatching(query as CFDictionary, nil)

        switch status {
        case errSecSuccess: // There is a copy of data that already exists
            log.text("[\(type(of: self))].\(#function) errSecSuccess")
            // Update the keychain item
            var updateKeychainItem: [String: Any] = [:]

            updateKeychainItem[String(kSecValueData)] = secretData
            status = SecItemUpdate(query as CFDictionary, updateKeychainItem as CFDictionary)

            if status != errSecSuccess {
                let error = PerseusKeyChainError.unhandledError(from: status)
                log.text(error.logText, .error)

                throw error
            }

            log.text("[\(type(of: self))].\(#function) Secret updated", .notice)
            return

        case errSecItemNotFound: // There is no copy of data that found in keychain
            log.text("[\(type(of: self))].\(#function) errSecItemNotFound")
            // Add new keychain item
            query[String(kSecValueData)] = secretData

            status = SecItemAdd(query as CFDictionary, nil)

            if status != errSecSuccess {
                let error = PerseusKeyChainError.unhandledError(from: status)
                log.text(error.logText, .error)

                throw error
            }
            log.text("[\(type(of: self))].\(#function) Secret added", .notice)
            return

        default:
            let error = PerseusKeyChainError.unhandledError(from: status)
            log.text(error.logText, .error)

            throw error
        }
    }

    public func remove(_ secret: SecretCredentials) throws {

        let query = secret.keychainQuery
        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            let error = PerseusKeyChainError.unhandledError(from: status)
            log.text(error.logText, .error)

            throw error
        }

        switch status {
        case errSecSuccess:
            log.text("[\(type(of: self))].\(#function) Secret removed", .notice)
            return

        case errSecItemNotFound:
            let error = PerseusKeyChainError.noData
            log.text(error.logText, .error)

            throw error

        default:
            let error = PerseusKeyChainError.unhandledError(from: status)
            log.text(error.logText, .error)

            throw error
        }
    }

    public func load(_ secret: SecretCredentials) throws -> String {

        // Get keychain query to load secret
        let query = secret.keychainLoadQuery

        // Make a request to load a secret
        var result: AnyObject?
        let status = withUnsafeMutablePointer(to: &result) {
            SecItemCopyMatching(query as CFDictionary, $0)
        }

        // Get secret value or return empty string
        switch status {

        case errSecSuccess:
            guard
                let queriedItem = result as? [String: Any],
                let secretData = queriedItem[String(kSecValueData)] as? Data,
                let secret = String(data: secretData, encoding: .utf8)
            else {
                let error = PerseusKeyChainError.string2DataError
                let logText = "[\(type(of: self))].\(#function) case errSecSuccess: "
                log.text(logText + error.logText, .error)

                throw error
            }

            log.text("[\(type(of: self))].\(#function) Secret loaded", .notice)
            return secret

        case errSecItemNotFound:
            let error = PerseusKeyChainError.noData
            let logText = "[\(type(of: self))].\(#function) case errSecItemNotFound: "
            log.text(logText + error.logText, .notice)

            throw error

        default:
            let error = PerseusKeyChainError.unhandledError(from: status)
            let logText = "[\(type(of: self))].\(#function) case default: "
            log.text(logText + error.logText, .error)

            throw error
        }
    }
}
