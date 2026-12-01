//
//  GeoCodingProvider.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7534 (20.08.2026.)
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

public enum GeoCodingProvider: Int, CaseIterable, CustomStringConvertible, Codable {

    case serviceOpenMeteo      = 0 // Version 1
    case serviceOpenWeatherMap = 1 // Version 1.0

    public var marketName: String {
        switch self {
        case .serviceOpenMeteo:
            return marketNameOpenMeteo
        case .serviceOpenWeatherMap:
            return marketNameOpenWeather
        }
    }

    public var marketNameWebLink: String {
        switch self {
        case .serviceOpenMeteo:
            return linkOpenMeteo
        case .serviceOpenWeatherMap:
            return linkOpenWeather
        }
    }

    public var description: String {
        return "\(marketName)"
    }
}
