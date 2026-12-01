//
//  main.swift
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

// MARK: - The logger

let report = PerseusLogger.Report(limited: 30000)

log.turned = .on

log.customActionOnMessage = report.report(_:)
log.text(loadCPLProfile("CPLConfig").info, .info)

// MARK: - The start line

log.text("The start line...", .info)

AppGlobals.setup()

let app = NSApplication.shared
let appPurpose = NSClassFromString("TestingAppDelegate") as? NSObject.Type
let appDelegate = appPurpose?.init() ?? AppDelegate()

ContentCoordinator.start()

// MARK: - The app's run

log.text("The app is about to run...", .info)

app.setActivationPolicy(.accessory)
app.delegate = appDelegate as? NSApplicationDelegate
app.activate(ignoringOtherApps: true)

app.run()
