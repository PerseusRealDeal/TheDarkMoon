//
//  OptionsViewPresenter.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7532 (20.11.2025).
//
//  Copyright © 7534 — 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7534 — 7535 PerseusRealDeal
//
//  The year starts from the creation of the World in the Star temple, a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//
// swiftlint:disable file_length
//

import Foundation

// MARK: - OptionsWindow Communication

protocol OptionsViewDelegate: MVPViewDelegate {

    func onViewDidAppear()
    func onViewWillDisappear()

    func refreshStatusMenusOptions()
}

// MARK: - OptionsWindow Business Logic

class OptionsViewPresenter: MVPPresenter {

    // MARK: - Initialization

    init(view: OptionsViewDelegate) {
        super.init(view: view)
        log.text("[\(type(of: self))].\(#function)")
    }

    // MARK: - Life Circle

    func viewDidLoad() {
        log.text("[\(type(of: self))].\(#function)")

        guard let view = view as? OptionsViewDelegate else { return }

        view.setupUI()

        view.makeUp()
        view.localize()
    }

    func viewDidAppear() {
        log.text("[\(type(of: self))].\(#function)")

        guard let view = view as? OptionsViewDelegate else { return }

        view.onViewDidAppear()
    }

    func viewWillDisappear() {
        log.text("[\(type(of: self))].\(#function)")

        guard let view = view as? OptionsViewDelegate else { return }

        view.onViewWillDisappear()
    }

    // MARK: - Business Contract

    func forceDarkMode(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        switch index {
        case 0:
            DarkModeAgent.force(.off)
        case 1:
            DarkModeAgent.force(.on)
        case 2:
            DarkModeAgent.force(.auto)
        default:
            break
        }
    }

    func forceLanguage(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        switch index {
        case 0:
            AppOptions.languageOption = .en
        case 1:
            AppOptions.languageOption = .ru
        case 2:
            AppOptions.languageOption = .system
        default:
            return
        }

        LanguageSwitcher.switchLanguageIfNeeded(AppOptions.languageOption)
    }

    func forceTimeFormat(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        switch index {
        case 0:
            AppOptions.timeFormatOption = .hour24
        case 1:
            AppOptions.timeFormatOption = .hour12
        case 2:
            AppOptions.timeFormatOption = .system
        default:
            return
        }

        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceTemperatureUnit(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        switch index {
        case 0:
            AppOptions.temperatureOption = .standard
        case 1:
            AppOptions.temperatureOption = .metric
        case 2:
            AppOptions.temperatureOption = .imperial
        default:
            return
        }

        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceWindSpeedUnit(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        switch index {
        case 0:
            AppOptions.windSpeedOption = .ms
        case 1:
            AppOptions.windSpeedOption = .kmh
        case 2:
            AppOptions.windSpeedOption = .mph
        default:
            return
        }

        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forcePressureUnit(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        switch index {
        case 0:
            AppOptions.pressureOption = .hPa
        case 1:
            AppOptions.pressureOption = .mmHg
        case 2:
            AppOptions.pressureOption = .mb
        default:
            return
        }

        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceDistanceUnit(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        switch index {
        case 0:
            AppOptions.distanceOption = .kilometre
        case 1:
            AppOptions.distanceOption = .mile
        default:
            return
        }

        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceSessions() {
        log.text("[\(type(of: self))].\(#function)", .notice)

        AppGlobals.notificationCenter.post(
            Notification.init(
                name: .proxyCredentialsChangedNotification,
                object: nil,
                userInfo: nil
            )
        )
    }

    func forceStatusMenus(_ turned: Bool) {
        log.text("[\(type(of: self))].\(#function) \(turned)", .notice)

        AppOptions.statusMenusOption = turned
        AppGlobals.notificationCenter.post(
            Notification.init(name: .updateCurrentWeatherByTimerCommand)
        )

        log.text("[\(type(of: self))].\(#function)", .info)
    }

    func forceStatusMenusUpdatePeriod(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        guard
            let period = StatusMenusUpdatePeriodOption(rawValue: index)
        else {
            (view as? OptionsViewDelegate)?.refreshStatusMenusOptions()
            return
        }

        AppOptions.statusMenusPeriodOption = period
        AppGlobals.notificationCenter.post(
            Notification.init(name: .updateCurrentWeatherByTimerCommand)
        )
    }

    func forceStatusMenusTwoLines(_ turned: Bool) {
        log.text("[\(type(of: self))].\(#function) \(turned)", .notice)

        AppOptions.statusMenusViewOptions.twoLines = turned
        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceStatusMenusSecondLine(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        guard
            let parameter = MeteoParameter(rawValue: index)
        else {
            (view as? OptionsViewDelegate)?.refreshStatusMenusOptions()
            return
        }

        AppOptions.statusMenusViewOptions.secondLine = parameter
        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceStatusMenusToolTipLeft(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        guard
            let parameter = MeteoParameter(rawValue: index)
        else {
            (view as? OptionsViewDelegate)?.refreshStatusMenusOptions()
            return
        }

        AppOptions.statusMenusViewOptions.toolTipLeft = parameter
        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceStatusMenusToolTipRight(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        guard
            let parameter = MeteoParameter(rawValue: index)
        else {
            (view as? OptionsViewDelegate)?.refreshStatusMenusOptions()
            return
        }

        AppOptions.statusMenusViewOptions.toolTipRight = parameter
        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceMeteoDataProviderSelected(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        guard
            let currentMeteoProvider = MeteoProvider(rawValue: index)
        else {
            (view as? OptionsViewDelegate)?.refreshStatusMenusOptions()
            return
        }

        AppOptions.currentMeteoProviderOption = currentMeteoProvider

        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func forceGeoDataProviderSelected(_ index: Int) {
        log.text("[\(type(of: self))].\(#function) \(index)", .notice)

        guard
            let currentGeoProvider = GeoCodingProvider(rawValue: index)
        else {
            (view as? OptionsViewDelegate)?.refreshStatusMenusOptions()
            return
        }

        AppOptions.currentGeoProviderOption = currentGeoProvider

        AppGlobals.notificationCenter.post(
            Notification.init(name: .meteoDataOptionsNotification)
        )
    }

    func resetToDefaults() {
        log.text("[\(type(of: self))].\(#function)", .notice)

        let ud = AppGlobals.userDefaults

        ud.removeObject(forKey: DARK_MODE_SETTINGS_KEY)
        ud.removeObject(forKey: LANGUAGE_OPTION_KEY)
        ud.removeObject(forKey: TEMPERATURE_OPTION_KEY)
        ud.removeObject(forKey: WINDSPEED_OPTION_KEY)
        ud.removeObject(forKey: PRESSURE_OPTION_KEY)
        ud.removeObject(forKey: TIME_OPTION_KEY)
        ud.removeObject(forKey: DISTANCE_OPTION_KEY)
        ud.removeObject(forKey: SUGGESTIONS_REQUEST_OPTION_KEY)
        ud.removeObject(forKey: STATUSMENUS_OPTION_KEY)
        ud.removeObject(forKey: STATUSMENUS_PERIOD_OPTION_KEY)
        ud.removeObject(forKey: STATUSMENUS_VIEW_OPTIONS_KEY)
        ud.removeObject(forKey: GEOCODING_PROVIDER_OPTION_KEY)
        ud.removeObject(forKey: METEO_PROVIDER_OPTION_KEY)
        ud.removeObject(forKey: PROXY_OPTION_KEY)

        ud.removeObject(forKey: DARK_MODE_USER_CHOICE_KEY)
        DarkModeAgent.force(DARK_MODE_USER_CHOICE_DEFAULT)

        (view as? OptionsViewDelegate)?.onViewDidAppear()

        let nc = AppGlobals.notificationCenter

        nc.post(Notification.init(name: .updateCurrentWeatherByTimerCommand))
        nc.post(Notification.init(name: .meteoDataOptionsNotification))
        nc.post(Notification.init(name: .proxyCredentialsChangedNotification))

        LanguageSwitcher.switchLanguageIfNeeded(AppOptions.languageOption)
    }

    func deleteSecrets() {
        log.text("[\(type(of: self))].\(#function)", .notice)

        let ud = AppGlobals.userDefaults
        let nc = AppGlobals.notificationCenter

        // Remove UserDefaults items

        ud.removeObject(forKey: PROXY_OPTION_KEY)
        ud.removeObject(forKey: PROXY_SERVER_PORT_KEY)

        // Remove KeyChein items

        AppOptions.proxyLoginPassword = nil
        AppOptions.keyOpenWeatherAPIOption = nil

        // Refresh

        (view as? OptionsViewDelegate)?.onViewDidAppear()

        // Proxy Credentials Changed

        nc.post(Notification.init(name: .proxyCredentialsChangedNotification))
    }
}
