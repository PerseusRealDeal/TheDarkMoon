//
//  AppUserDefaults.swift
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
// swiftlint:disable file_length
//

import Foundation

// MARK: - Debug API Samples

let useOpenMeteoSuggestionsSample = false
let useOpenWeatherSuggestionsSample = false

let useOpenMeteoCurrentSample = false
let useOpenMeteoForecastSample = false

let useOpenWeatherMapCurrentSample = false
let useOpenWeatherMapForecastSample = false

// MARK: - Debug Proxy

let useProxyDebug = false

let proxyCredentialsServerPortDebug = "" // ip/domain:port
let proxyCredentialsLoginPasswordDebug = "" // login:password

let proxyServerPortDebug: PerseusProxyServerPort? =
PerseusProxyServerPort(proxyCredentialsServerPortDebug)
let proxyLoginPasswordDebug: PerseusProxyLoginPassword? =
PerseusProxyLoginPassword(proxyCredentialsLoginPasswordDebug)

// MARK: - KeyChain Credentials

// TODO: Add "Delete Secrets from KeyChein" as an end-user option e.g. button.

let proxyKeyChain = (service: "Snowman Proxy Service",
                     account: "Snowman",
                     description: "Proxy Login and Password")

let openWeatherKeyChain = (service: "Snowman Weather Service",
                           account: "Snowman",
                           description: "OpenWeatherMap API key")

// MARK: - Notifications

extension Notification.Name {
    // Look at Notifications.swift file.
}

// MARK: - Keys

// public let OPEN_WEATHER_API_KEY_OPTION_KEY = "OPEN_WEATHER_API_OPTION_KEY"
let OPEN_WEATHER_API_KEY_TEXT_LIMIT = 32
let PROXY_CREDENTIALS_TEXT_LIMIT = 64

let PROXY_OPTION_KEY = "PROXY_OPTION_KEY"
let PROXY_OPTION_DEFAULT = false

let LANGUAGE_OPTION_KEY = "LANGUAGE_OPTION_KEY"
let LANGUAGE_OPTION_DEFAULT = LanguageOption.system

let TEMPERATURE_OPTION_KEY = "TEMPERATURE_OPTION_KEY"
let TEMPERATURE_OPTION_DEFAULT = TemperatureOption.imperial

let WINDSPEED_OPTION_KEY = "WINDSPEED_OPTION_KEY"
let WINDSPEED_OPTION_DEFAULT = WindSpeedOption.mph

let PRESSURE_OPTION_KEY = "PRESSURE_OPTION_KEY"
let PRESSURE_OPTION_DEFAULT = PressureOption.mb

let TIME_OPTION_KEY = "TIME_OPTION_KEY"
let TIME_OPTION_DEFAULT = TimeFormatOption.system

let DISTANCE_OPTION_KEY = "DISTANCE_OPTION_KEY"
let DISTANCE_OPTION_DEFAULT = LengthOption.mile

let SUGGESTIONS_REQUEST_OPTION_KEY = "SUGGESTIONS_REQUEST_OPTION_KEY"
let SUGGESTIONS_REQUEST_OPTION_DEFAULT = false

let FAVORITE_LOCATIONS_OPTION_KEY = "FAVORITE_LOCATIONS_OPTION_KEY"
let FAVORITE_LOCATIONS_OPTION_DEFAULT: [Location] =
[
    Location(isCurrent: true, isOnDisplay: true)
]

let STATUSMENUS_OPTION_KEY = "STATUSMENUS_OPTION_KEY"
let STATUSMENUS_OPTION_DEFAULT = false

let STATUSMENUS_PERIOD_OPTION_KEY = "STATUSMENUS_PERIOD_OPTION_KEY"
let STATUSMENUS_PERIOD_OPTION_DEFAULT = StatusMenusUpdatePeriodOption.none

let STATUSMENUS_VIEW_OPTIONS_KEY = "STATUSMENUS_VIEW_OPTION_KEY"
let STATUSMENUS_VIEW_OPTIONS_DEFAULT = StatusMenusViewOptions(
    twoLines: false, secondLine: .wind, toolTipLeft: .direction, toolTipRight: .gust
)

let METEO_PROVIDER_OPTION_KEY = "METEO_PROVIDER_OPTION_KEY"
let METEO_PROVIDER_OPTION_DEFAULT = MeteoProvider.serviceOpenMeteo

let GEOCODING_PROVIDER_OPTION_KEY = "GEOCODING_PROVIDER_OPTION_KEY"
let GEOCODING_PROVIDER_OPTION_DEFAULT = GeoCodingProvider.serviceOpenMeteo

let PROXY_SERVER_PORT_KEY = "PROXY_SERVER_PORT_KEY"
let PROXY_SERVER_PORT_DEFAULT = ""

// MARK: - User Defaults

// swiftlint:disable:next type_body_length
class AppOptions {

    // MARK: - Special options

    public static var autoSuggestionsRequestOption: Bool {
        get {
            let ud = AppGlobals.userDefaults

            let result = ud.valueExists(forKey: SUGGESTIONS_REQUEST_OPTION_KEY) ?
            ud.bool(forKey: SUGGESTIONS_REQUEST_OPTION_KEY) :
            SUGGESTIONS_REQUEST_OPTION_DEFAULT

            return result
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue, forKey: SUGGESTIONS_REQUEST_OPTION_KEY)
        }
    }

    public static var favoriteLocationsOption: [Location] {
        get {
            let ud = AppGlobals.userDefaults
            if let savedArray = ud.data(forKey: FAVORITE_LOCATIONS_OPTION_KEY) {
                let decoder = JSONDecoder()
                if let loadedArray = try? decoder.decode([Location].self, from: savedArray) {
                    return loadedArray
                }
            }
            return FAVORITE_LOCATIONS_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            let encoder = JSONEncoder()
            if let encoded = try? encoder.encode(newValue) {
                ud.set(encoded, forKey: FAVORITE_LOCATIONS_OPTION_KEY)
            }
        }
    }

    // MARK: - StatusMenus Options

    public static var statusMenusOption: Bool {
        get {
            let ud = AppGlobals.userDefaults

            let result = ud.valueExists(forKey: STATUSMENUS_OPTION_KEY) ?
            ud.bool(forKey: STATUSMENUS_OPTION_KEY) : STATUSMENUS_OPTION_DEFAULT

            return result
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue, forKey: STATUSMENUS_OPTION_KEY)
        }
    }

    public static var statusMenusPeriodOption: StatusMenusUpdatePeriodOption {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: STATUSMENUS_PERIOD_OPTION_KEY) ?
            ud.integer(forKey: STATUSMENUS_PERIOD_OPTION_KEY) :
            STATUSMENUS_PERIOD_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = StatusMenusUpdatePeriodOption.init(rawValue: rawValue) {
                return result
            }

            // Return default saved value in any other case

            ud.setValue(STATUSMENUS_PERIOD_OPTION_DEFAULT.rawValue,
                        forKey: STATUSMENUS_PERIOD_OPTION_KEY)
            return STATUSMENUS_PERIOD_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: STATUSMENUS_PERIOD_OPTION_KEY)
        }
    }

    public static var statusMenusViewOptions: StatusMenusViewOptions {
        get {
            let ud = AppGlobals.userDefaults
            if let savedStruct = ud.data(forKey: STATUSMENUS_VIEW_OPTIONS_KEY) {

                let decoder = JSONDecoder()

                if let loadedStruct = try? decoder.decode(
                    StatusMenusViewOptions.self,
                    from: savedStruct
                ) {
                    return loadedStruct
                }
            }
            return STATUSMENUS_VIEW_OPTIONS_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            let encoder = JSONEncoder()
            if let encoded = try? encoder.encode(newValue) {
                ud.set(encoded, forKey: STATUSMENUS_VIEW_OPTIONS_KEY)
            }
        }
    }

    public static var currentMeteoProviderOption: MeteoProvider {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: METEO_PROVIDER_OPTION_KEY) ?
            ud.integer(forKey: METEO_PROVIDER_OPTION_KEY) :
            METEO_PROVIDER_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = MeteoProvider.init(rawValue: rawValue) {
                return result
            }

            // Return default saved value in any other case

            ud.setValue(METEO_PROVIDER_OPTION_DEFAULT.rawValue,
                        forKey: METEO_PROVIDER_OPTION_KEY)
            return METEO_PROVIDER_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: METEO_PROVIDER_OPTION_KEY)
        }
    }

    public static var currentGeoProviderOption: GeoCodingProvider {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: GEOCODING_PROVIDER_OPTION_KEY) ?
            ud.integer(forKey: GEOCODING_PROVIDER_OPTION_KEY) :
            GEOCODING_PROVIDER_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = GeoCodingProvider.init(rawValue: rawValue) {
                return result
            }

            // Return default saved value in any other case

            ud.setValue(GEOCODING_PROVIDER_OPTION_DEFAULT.rawValue,
                        forKey: GEOCODING_PROVIDER_OPTION_KEY)
            return GEOCODING_PROVIDER_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: GEOCODING_PROVIDER_OPTION_KEY)
        }
    }

    // MARK: - Proxy Credentials

    public static var proxyOption: Bool {
        get {
            let ud = AppGlobals.userDefaults

            let result = ud.valueExists(forKey: PROXY_OPTION_KEY) ?
            ud.bool(forKey: PROXY_OPTION_KEY) : PROXY_OPTION_DEFAULT

            return result
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue, forKey: PROXY_OPTION_KEY)
        }
    }

    public static var proxyServerPort: String? {
        get {
            let ud = AppGlobals.userDefaults

            let result = ud.valueExists(forKey: PROXY_SERVER_PORT_KEY) ?
            ud.string(forKey: PROXY_SERVER_PORT_KEY) : PROXY_SERVER_PORT_DEFAULT

            return result
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue, forKey: PROXY_SERVER_PORT_KEY)
        }
    }

    public static var proxyLoginPassword: String? {
        get {
            // Secret
            let defender = AppGlobals.dataDefender
            var secret: String?

            // Load value from Keychain
            do {
                let credentials = SecretCredentials(
                    service: proxyKeyChain.service,
                    account: proxyKeyChain.account,
                    description: proxyKeyChain.description
                )

                secret = try defender.load(credentials)
            } catch PerseusKeyChainError.unhandledError {
                return nil // Rejected to load a value
            } catch {
                return "" // There's no value
            }

            // The value should meet PROXY_CREDENTIALS_TEXT_LIMIT
            guard let text = secret, !text.isEmpty else { return secret }

            let limit = PROXY_CREDENTIALS_TEXT_LIMIT

            if text.count > limit {
                log.text("[\(type(of: self))].\(#function) Out of length", .error)
            }

            return secret
        }
        set {
            let value = newValue ?? ""

            // Update secret value
            let defender = AppGlobals.dataDefender
            let credentials = SecretCredentials(
                secret: value,
                service: proxyKeyChain.service,
                account: proxyKeyChain.account,
                description: proxyKeyChain.description
            )

            if value.isEmpty {
                // Remove secret
                do {
                    try defender.remove(credentials)
                    log.text("[\(type(of: self))].\(#function) Removed", .notice)
                } catch {
                    log.text("[\(type(of: self))].\(#function) Catched: \(error)", .error)
                }
            } else {
                // Save secret
                do {
                    try defender.save(credentials)
                    log.text("[\(type(of: self))].\(#function) Saved", .notice)
                } catch {
                    log.text("[\(type(of: self))].\(#function) Catched: \(error)", .error)
                }
            }
        }
    }

    // MARK: - OpenWeather API Key Option

    public static var keyOpenWeatherAPIOption: String? {
        get {
            // Secret
            let defender = AppGlobals.dataDefender
            var secret: String?

            // Load value from Keychain
            do {
                let credentials = SecretCredentials(
                    service: openWeatherKeyChain.service,
                    account: openWeatherKeyChain.account,
                    description: openWeatherKeyChain.description
                )

                secret = try defender.load(credentials)
            } catch PerseusKeyChainError.unhandledError {
                return nil // Rejected to load a value
            } catch {
                return "" // There's no value
            }

            // The value should meet OPEN_WEATHER_API_KEY_TEXT_LIMIT
            guard let text = secret, !text.isEmpty else { return secret }

            let limit = OPEN_WEATHER_API_KEY_TEXT_LIMIT

            if text.count > limit {
                log.text("[\(type(of: self))].\(#function) Out of length", .error)
            }

            return secret
        }
        set {
            let value = newValue ?? ""

            // Update secret value
            let defender = AppGlobals.dataDefender
            let credentials = SecretCredentials(
                secret: value,
                service: openWeatherKeyChain.service,
                account: openWeatherKeyChain.account,
                description: openWeatherKeyChain.description
            )

            if value.isEmpty {
                // Remove secret
                do {
                    try defender.remove(credentials)
                    log.text("[\(type(of: self))].\(#function) Removed", .notice)
                } catch {
                    log.text("[\(type(of: self))].\(#function) \(error)", .error)
                }
            } else {
                // Save secret
                do {
                    try defender.save(credentials)
                    log.text("[\(type(of: self))].\(#function) Saved", .notice)
                } catch {
                    log.text("[\(type(of: self))].\(#function) \(error)", .error)
                }
            }
        }
    }

    // MARK: - Language Option

    public static var languageOption: LanguageOption {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: LANGUAGE_OPTION_KEY) ?
                ud.integer(forKey: LANGUAGE_OPTION_KEY) : LANGUAGE_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = LanguageOption.init(rawValue: rawValue) { return result }

            // Return default saved value in any other case

            ud.setValue(LANGUAGE_OPTION_DEFAULT.rawValue, forKey: LANGUAGE_OPTION_KEY)
            return LANGUAGE_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: LANGUAGE_OPTION_KEY)
        }
    }

    // MARK: - Temperature Option

    public static var temperatureOption: TemperatureOption {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: TEMPERATURE_OPTION_KEY) ?
                ud.integer(forKey: TEMPERATURE_OPTION_KEY) :
                    TEMPERATURE_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = TemperatureOption.init(rawValue: rawValue) { return result }

            // Return default saved value in any other case

            ud.setValue(TEMPERATURE_OPTION_DEFAULT.rawValue, forKey: TEMPERATURE_OPTION_KEY)
            return TEMPERATURE_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: TEMPERATURE_OPTION_KEY)
        }
    }

    // MARK: - Wind Speed Option

    public static var windSpeedOption: WindSpeedOption {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: WINDSPEED_OPTION_KEY) ?
                ud.integer(forKey: WINDSPEED_OPTION_KEY) :
                    WINDSPEED_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = WindSpeedOption.init(rawValue: rawValue) { return result }

            // Return default saved value in any other case

            ud.setValue(WINDSPEED_OPTION_DEFAULT.rawValue, forKey: WINDSPEED_OPTION_KEY)
            return WINDSPEED_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: WINDSPEED_OPTION_KEY)
        }
    }

    // MARK: - Pressure

    public static var pressureOption: PressureOption {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: PRESSURE_OPTION_KEY) ?
                ud.integer(forKey: PRESSURE_OPTION_KEY) :
                    PRESSURE_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = PressureOption.init(rawValue: rawValue) { return result }

            // Return default saved value in any other case

            ud.setValue(PRESSURE_OPTION_DEFAULT.rawValue, forKey: PRESSURE_OPTION_KEY)
            return PRESSURE_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: PRESSURE_OPTION_KEY)
        }
    }

    // MARK: - Time Format

    public static var timeFormatOption: TimeFormatOption {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: TIME_OPTION_KEY) ?
                ud.integer(forKey: TIME_OPTION_KEY) :
                    TIME_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = TimeFormatOption.init(rawValue: rawValue) { return result }

            // Return default saved value in any other case

            ud.setValue(TIME_OPTION_DEFAULT.rawValue, forKey: TIME_OPTION_KEY)
            return TIME_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: TIME_OPTION_KEY)
        }
    }

    // MARK: - Length of Distance

    public static var distanceOption: LengthOption {
        get {
            // Load enum Int value

            let ud = AppGlobals.userDefaults

            let rawValue = ud.valueExists(forKey: DISTANCE_OPTION_KEY) ?
                ud.integer(forKey: DISTANCE_OPTION_KEY) :
                DISTANCE_OPTION_DEFAULT.rawValue

            // Try to cast Int value to enum

            if let result = LengthOption.init(rawValue: rawValue) { return result }

            // Return default saved value in any other case

            ud.setValue(DISTANCE_OPTION_DEFAULT.rawValue, forKey: DISTANCE_OPTION_KEY)
            return DISTANCE_OPTION_DEFAULT
        }
        set {
            let ud = AppGlobals.userDefaults
            ud.setValue(newValue.rawValue, forKey: DISTANCE_OPTION_KEY)
        }
    }
}

// MARK: - RESET OPTIONS

extension AppOptions {

    public static func removeAll() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        let ud = AppGlobals.userDefaults

        ud.removeObject(forKey: DARK_MODE_USER_CHOICE_KEY)
        ud.removeObject(forKey: DARK_MODE_SETTINGS_KEY)

        ud.removeObject(forKey: LANGUAGE_OPTION_KEY)

        ud.removeObject(forKey: SUGGESTIONS_REQUEST_OPTION_KEY)
        ud.removeObject(forKey: FAVORITE_LOCATIONS_OPTION_KEY)

        ud.removeObject(forKey: STATUSMENUS_OPTION_KEY)
        ud.removeObject(forKey: STATUSMENUS_PERIOD_OPTION_KEY)
        ud.removeObject(forKey: STATUSMENUS_VIEW_OPTIONS_KEY)

        ud.removeObject(forKey: METEO_PROVIDER_OPTION_KEY)
        ud.removeObject(forKey: GEOCODING_PROVIDER_OPTION_KEY)

        ud.removeObject(forKey: TEMPERATURE_OPTION_KEY)
        ud.removeObject(forKey: WINDSPEED_OPTION_KEY)
        ud.removeObject(forKey: PRESSURE_OPTION_KEY)
        ud.removeObject(forKey: TIME_OPTION_KEY)
        ud.removeObject(forKey: DISTANCE_OPTION_KEY)

        ud.removeObject(forKey: PROXY_OPTION_KEY)
        ud.removeObject(forKey: PROXY_SERVER_PORT_KEY)

        self.proxyLoginPassword = nil // Remove from KeyChain
        self.keyOpenWeatherAPIOption = nil // Remove from KeyChain
    }
}

// MARK: Status Menus view options

public struct StatusMenusViewOptions: Codable {

    public var twoLines: Bool

    public var secondLine: MeteoParameter
    public var toolTipLeft: MeteoParameter
    public var toolTipRight: MeteoParameter

}
