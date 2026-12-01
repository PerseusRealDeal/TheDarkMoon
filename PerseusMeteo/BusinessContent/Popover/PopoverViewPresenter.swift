//
//  PopoverViewPresenter.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7534 (03.12.2025.)
//
//  Copyright © 7534 — 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7534 — 7535 PerseusRealDeal
//
//  The year starts from the creation of World in Star temple, according to a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

import Foundation

// MARK: - PopoverView Communication

protocol PopoverViewDelegate: MVPViewDelegate { }

// MARK: - PopoverView Business Logic

class PopoverViewPresenter: MVPPresenter {

    // MARK: - Initialization

    init(view: PopoverViewDelegate) {
        super.init(view: view)
    }

    // MARK: - Life Circle

    func viewDidLoad() {

        log.message("[\(type(of: self))].\(#function)")

        view?.setupUI()

        view?.makeUp()
        view?.localize()
    }

    // MARK: - Business Contract

    func performQuit() {
        // AppOptions.removeAll()
        quitTheApp()
    }

    func performFetchMeteo(_ category: MeteoDataCategory) {

        log.message("[\(type(of: self))].\(#function)")

        switch category {
        case .currentWeather:
            if AppOptions.statusMenusPeriodOption == .none {
                ContentCoordinator.callWeather()
            } else {
                ContentCoordinator.startUpdateTimerIfNeeded()
            }
        case .forecast:
            ContentCoordinator.callForecast()
        }
    }

    func performCancellation(_ category: MeteoDataCategory) {

        log.message("[\(type(of: self))].\(#function)")

        switch category {
        case .currentWeather:
            ContentCoordinator.cancellWeatherCall()
        case .forecast:
            ContentCoordinator.cancellForecastCall()
        }
    }
}
