//
//  AppGlobals.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7531.
//
//  Copyright © 7531 - 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7531 - 7535 PerseusRealDeal
//
//  The year starts from the creation of the World in the Star temple, a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

import Cocoa

let marketNameOpenWeather = "OpenWeather"
let marketNameOpenMeteo = "Open-Meteo"

// To adjust DarkMode appearance for HighSierra
var isHighSierra: Bool { // true for HighSierra
    if #available(macOS 10.14, *) {
        return false
    }
    return true
}

// Multiline status menus view not available in legacy OS line
var isLegacy: Bool { // true for High Sierra, Mojave, Catalina
    if #available(macOS 11.0, *) {
        return false
    }
    return true
}

// MARK: - App Globals

struct AppGlobals {

    // MARK: - App version localized info

    static var theAppVersionLocalized: String {
        guard
            let ver = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString")
        else {
            return ""
        }
        return "Label: The App Version".localizedValue + ": \(ver)"
    }

    // MARK: - Constants

    // Don't be shy. Step into the light: 79eefe16f6e4714470502074369fc77b
    static let theKeyOpenWeatherAPI = ""

    static let theAppLogoImageName = "Icon"
    static let theMeteoProviderName = "/\\__/\\"

    static let theFavoritesLimit: Int = 7

    // MARK: - Business Data

    static var currentLocation: GeoPoint? {
        didSet {
            guard let description = currentLocation?.description else {
                log.text("[\(type(of: self))].\(#function) Erased", .notice)
                return
            }

            log.text("[\(type(of: self))].\(#function) \(description) Updated", .notice)
            ContentCoordinator.startUpdateTimerIfNeeded()
        }
    }

    static var suggestion: Location? {
        didSet {
            guard
                let description = suggestion?.description,
                let point = suggestion?.point
            else {
                log.text("[\(type(of: self))].\(#function) Erased", .notice)
                return
            }

            let selected = "\(description): \(point)"
            log.text("[\(type(of: self))].\(#function) \(selected)", .notice)
        }
    }

    static var weather: (data: Data, source: MeteoProvider)? {
        didSet {

            if weather == nil {
                currentReader.clearData()
                log.text("[\(type(of: self))].\(#function) Erased", .notice)
                return
            }

            let logmsg = "json:\n\(weather?.data.prettyPrinted ?? "")"
            log.text("[\(type(of: self))].\(#function) \(logmsg)", .notice, .standard)

            currentReader.responseClientReceivedTime = Int(Date().timeIntervalSince1970)
            currentReader.refreshData()
        }
    }

    static var forecast: (data: Data, source: MeteoProvider)? {
        didSet {

            if forecast == nil {
                forecastReader.clearData()
                log.text("[\(type(of: self))].\(#function) Erased", .notice)
                return
            }

            // let logmsg = "Refreshed"
            // log.text("[\(type(of: self))].\(#function) \(logmsg)", .notice)

            let logmsg = "json:\n\(forecast?.data.prettyPrinted ?? "")"
            log.text("[\(type(of: self))].\(#function) \(logmsg)", .notice, .standard)

            forecastReader.responseClientReceivedTime = Int(Date().timeIntervalSince1970)
            forecastReader.refreshData()
        }
    }

    // MARK: - System Services

    static let userDefaults = UserDefaults.standard
    static let notificationCenter = NotificationCenter.default

    // MARK: - Custom Services

    static let languageSwitcher = LanguageSwitcher.shared
    static let dataDefender = PerseusDataDefender.shared

    // MARK: - Business Data Reading Services

    static let currentReader = CurrentReader.shared
    static let forecastReader = ForecastReader.shared

    // MARK: - Services Setup

    static func setup() {

        log.text("[\(type(of: self))].\(#function)", .info)

        CurrentReader.shared.path = { AppGlobals.weather }
        ForecastReader.shared.path = { AppGlobals.forecast }

        // Geo Logic Setup

        GeoAgent.currentAccuracy = DEFAULT_ACCURACY

        GeoCoordinator.shared.onStatusAllowed = {
            LocationDealer.requestCurrent()
            // LocationDealer.requestUpdatingLocation()
        }

        GeoCoordinator.shared.notifier = AppGlobals.notificationCenter

        GeoCoordinator.shared.locationRecieved = { point in
            AppGlobals.currentLocation = point
        }

        GeoCoordinator.shared.locationUpdatesRecieved = { updates in
            if let thelastone = updates.last {
                // log.text("Location Updates: \(updates.count)")
                // geolog.text("Location Updates: \(updates.count)", .debug, .custom)
                AppGlobals.currentLocation = thelastone
            }
        }
    }

    // MARK: - Contract Methods

    // To request API data, need for current, forecast, and suggestions
    static func getLocationPoint() -> GeoPoint? {

        log.text("[\(type(of: self))].\(#function)", .notice)

        var locationCardType: LocationType?

        if let type = ContentCoordinator.shared.screenPopover.viewLocation?.locationType {
            locationCardType = type
        } else {
            locationCardType = AppOptions.favoriteLocationsOption.first(where: {
                $0.isOnDisplay && $0.isCurrentLocation }) != nil ? .current : .favorite
        }

        guard let locationCard = locationCardType else { return nil }

        var point: GeoPoint?

        switch locationCard {
        case .suggestion:
            point = AppGlobals.suggestion?.point
        case .favorite:
            point = AppOptions.favoriteLocationsOption.first(where: { $0.isOnDisplay })?.point
        case .current:
            point = AppGlobals.currentLocation
        }

        return point
    }
}
