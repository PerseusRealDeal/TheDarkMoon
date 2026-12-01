//
//  ContentCoordinator.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7534 (02.12.2025.)
//
//  Copyright © 7534 - 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7534 - 7535 PerseusRealDeal
//
//  The year starts from the creation of World in Star temple, according to a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

import Foundation

class ContentCoordinator {

    // MARK: - Internals

    private var meteoClientManager: MeteoClientManager?
    private var updateTimer: Timer?

    // MARK: - Screens

    lazy var screenPopover = { () -> PopoverViewController in
        return PopoverViewController.storyboardInstance()
    }()

    lazy var screenOptions = { () -> OptionsWindowController in

        let screen = OptionsWindowController.storyboardInstance()
        screen.window?.level = .floating

        return screen
    }()

    lazy var screenSelfie = { () -> SelfieWindowController in

        let screen = SelfieWindowController.storyboardInstance()
        screen.window?.level = .floating

        return screen
    }()

    lazy var screenLogger = { () -> LoggerWindowController in

        let screen = LoggerWindowController.storyboardInstance()
        screen.window?.level = .floating

        return screen
    }()

    // MARK: - Components

    let statusMenus: StatusMenusPresenter

    // MARK: - Singletone

    static let shared = ContentCoordinator()

    // MARK: - Initialization

    init() {

        log.text("[\(type(of: self))].\(#function)", .info)

        statusMenus = StatusMenusPresenter()
        meteoClientManager = MeteoClientManager()

        // Observe StatusMenusItem events
        AppGlobals.notificationCenter.addObserver(
            self,
            selector: #selector(ContentCoordinator.shared.updateCurrentWeatherByTimer),
            name: NSNotification.Name.updateCurrentWeatherByTimerCommand,
            object: nil
        )
    }

    // MARK: - Contract

    static func start() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        // The statements before the app's delegate called put here

        shared.statusMenus.reloadData()
    }

    static func callWeather() {
        switch AppOptions.currentMeteoProviderOption {
        case .serviceOpenMeteo:
            shared.meteoClientManager?.fetchCurrentOpenMeteo()
        case .serviceOpenWeatherMap:
            shared.meteoClientManager?.fetchCurrentOpenWeather()
        }
    }

    static func callForecast() {
        switch AppOptions.currentMeteoProviderOption {
        case .serviceOpenMeteo:
            shared.meteoClientManager?.fetchForecastOpenMeteo()
        case .serviceOpenWeatherMap:
            shared.meteoClientManager?.fetchForecastOpenWeather()
        }
    }

    static func fetchSuggestions(_ search: String, geoAgent: GeoCodingProvider) {
        switch geoAgent {
        case .serviceOpenMeteo:
            shared.meteoClientManager?.fetchOpenMeteoSuggestions(search)
        case .serviceOpenWeatherMap:
            shared.meteoClientManager?.fetchOpenWeatherSuggestions(search)
        }
    }

    static func startUpdateTimerIfNeeded() {
        shared.updateCurrentWeatherByTimer()
    }

    static func deinitTimer() {
        shared.updateTimer?.invalidate()
    }

    static func cancellWeatherCall() {
        shared.meteoClientManager?.cancellWeatherCall()
    }

    static func cancellForecastCall() {
        shared.meteoClientManager?.cancellForecastCall()
    }

    static func cancellSuggestionsCall() {
        shared.meteoClientManager?.cancellSuggestionsCall()
    }

    // MARK: - Animation Progress Indicators

    static func startCurrentProgressIndicator() {
        shared.screenPopover.startAnimationProgressIndicator(.currentWeather)
    }

    static func startForecastProgressIndicator() {
        shared.screenPopover.startAnimationProgressIndicator(.forecast)
    }

    static func startSuggestionsProgressIndicator() {
        shared.screenPopover.viewLocation?.indicatorCircular.isHidden = false
        shared.screenPopover.viewLocation?.indicatorCircular.startAnimation(nil)
    }

    static func stopCurrentProgressIndicator() {
        shared.screenPopover.stopAnimationProgressIndicator(.currentWeather)
    }

    static func stopForecastProgressIndicator() {
        shared.screenPopover.stopAnimationProgressIndicator(.forecast)
    }

    static func stopSuggestionsProgressIndicator() {
        shared.screenPopover.viewLocation?.indicatorCircular.isHidden = true
        shared.screenPopover.viewLocation?.indicatorCircular.stopAnimation(nil)
    }

    // MARK: - Privacies

    @objc private func updateCurrentWeatherByTimer() {

        let main = ContentCoordinator.shared
        let currentMeteoSource = AppOptions.currentMeteoProviderOption

        main.updateTimer?.invalidate()
        main.statusMenus.reloadData()

        guard
            AppOptions.statusMenusOption == true,
            AppOptions.statusMenusPeriodOption != .none,
            let manager = main.meteoClientManager
        else {
            return
        }

        main.updateTimer = Timer.scheduledTimer(
            withTimeInterval: AppOptions.statusMenusPeriodOption.timeInterval,
            repeats: true) { _ in

                switch currentMeteoSource {
                case .serviceOpenMeteo:
                    manager.fetchCurrentOpenMeteo()
                case .serviceOpenWeatherMap:
                    manager.fetchCurrentOpenWeather()
                }

                log.text("[\(type(of: self))].\(#function) the timer fired!", .notice)
            }

        log.text("[\(type(of: self))].\(#function) the timer fired!", .notice)

        switch currentMeteoSource {
        case .serviceOpenMeteo:
            manager.fetchCurrentOpenMeteo()
        case .serviceOpenWeatherMap:
            manager.fetchCurrentOpenWeather()
        }
    }
}
