//
//  Notifications.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7535 (30.11.2026.)
//
//  Copyright © 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7535 PerseusRealDeal
//
//  The year starts from the creation of World in Star temple, according to a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

import Foundation

extension Notification.Name {

    // Weather changes

    public static let suggestionNotification =
    Notification.Name("suggestionNotification")
    public static let favoriteNotification =
    Notification.Name("favoriteNotification")
    public static let bookmarkNotification =
    Notification.Name("bookmarkNotification")

    // Options changes

    public static let meteoDataOptionsNotification =
    Notification.Name("meteoDataOptionsNotification")
    public static let updateCurrentWeatherByTimerCommand =
    Notification.Name("updateCurrentWeatherByTimerCommand")
    public static let proxyCredentialsChangedNotification =
    Notification.Name("proxyCredentialsChangedNotification")

}
