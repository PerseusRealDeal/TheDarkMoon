//
//  AppDelegate.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7531.
//
//  Copyright © 7531 - 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7531 - 7535 PerseusRealDeal
//
//  The year starts from the creation of World in Star temple, according to a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {

    func applicationDidFinishLaunching(_ aNotification: Notification) {

        log.text("[\(type(of: self))].\(#function)", .notice)

        // Observe system sleep events
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(systemWillSleep),
            name: NSWorkspace.willSleepNotification,
            object: nil
        )

        // Observe system wake events
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(systemDidWake),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )

        LanguageSwitcher.switchLanguageIfNeeded(AppOptions.languageOption)
        DarkModeAgent.force(DarkModeUserChoice)

        GeoCoordinator.reloadGeoComponents()
        ContentCoordinator.startUpdateTimerIfNeeded()

        log.text("Started with business matter purpose...", .notice)
    }

    @objc func systemWillSleep(_ notification: Notification) {
        log.text("[\(type(of: self))].\(#function) System is about to sleep", .notice)
        ContentCoordinator.deinitTimer()
    }

    @objc func systemDidWake(_ notification: Notification) {
        log.text("[\(type(of: self))].\(#function) System has woken up", .notice)
        ContentCoordinator.startUpdateTimerIfNeeded()
    }

    func applicationWillTerminate(_ aNotification: Notification) {

        ContentCoordinator.deinitTimer()

        ContentCoordinator.cancellWeatherCall()
        ContentCoordinator.cancellForecastCall()
        ContentCoordinator.cancellSuggestionsCall()

        // Unregister observers when the application terminates
        NSWorkspace.shared.notificationCenter.removeObserver(self)

        log.text("[\(type(of: self))].\(#function) The app terminated", .notice)
    }
}
