//
//  MeteoSourceReader.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7532.
//
//  Copyright © 7532 - 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7532 - 7535 PerseusRealDeal
//
//  The year starts from the creation of World in Star temple, according to a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

import Foundation

public class MeteoSourceReader: MeteoJsonAsDictionary {

    // MARK: - Internals

    internal let meteoCategory: MeteoDataCategory
    internal var meteoDictionary: MeteoDataDictionary?

    internal var meteoProvider: MeteoProvider? {

        log.text("[\(type(of: self))].\(#function) invoked")

        return self.jsonPath?()?.1
    }

    // MARK: - Properties

    public var responseClientReceivedTime: Int? {
        didSet {
            responseClientReceivedTime == nil ?
            log.text("[\(type(of: self))].\(#function) cleared", .notice) :
            log.text("[\(type(of: self))].\(#function) didSet", .notice)
        }
    }

    // MARK: - Init

    init(category: MeteoDataCategory) {
        self.meteoCategory = category
        super.init()

        log.text("[\(type(of: self))].\(#function)", .info)

        renewDictionary()
    }

    // MARK: - Contract

    public func clearData() {
        renewDictionary()
    }

    public func refreshData() {

        // Each time when meteo data changes, this method should be called.
        log.text("[\(type(of: self))].\(#function)")

        guard
            let meteoDictionary = self.meteoDictionary,
            let jsonSerializedAsDictionary = jsonAsDictionary,
            let provider = meteoProvider
        else {
            renewDictionary()
            return
        }

        // 1. The way to cach json meteo data as dictionary to reduce serialization calls.
        meteoDictionary.data = jsonSerializedAsDictionary

        // 2. The way to set appropriate parser up.
        if
            meteoCategory == .currentWeather,
            let meteoDictionary = meteoDictionary as? CurrentDictionary {

            switch provider {
            case .serviceOpenMeteo:
                meteoDictionary.parser = CurrentOpenMeteoParser()
            case .serviceOpenWeatherMap:
                meteoDictionary.parser = CurrentOpenWeatherParser()
            }
        }

        if
            meteoCategory == .forecast,
            let meteoDictionary = meteoDictionary as? ForecastDictionary {

            switch provider {
            case .serviceOpenMeteo:
                meteoDictionary.parser = ForecastOpenMeteoParser()
            case .serviceOpenWeatherMap:
                meteoDictionary.parser = ForecastOpenWeatherParser()
            }
        }

        // Reparse json data

        if let dictionary = meteoDictionary as? ForecastDictionary,
           let source = meteoDictionary.data {

            dictionary.timezone = dictionary.parser?.getTimeZone(from: source)
            dictionary.forecastDays = dictionary.parser?.getForecastDays(from: source)
        }
    }

    // MARK: - Privates

    private func renewDictionary() {

        responseClientReceivedTime = nil

        switch meteoCategory {
        case .currentWeather:
            meteoDictionary = CurrentDictionary()
        case .forecast:
            meteoDictionary = ForecastDictionary()
        }
    }
}
