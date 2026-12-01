//
//  TestingAppDelegate.swift
//  SnowmanTests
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

import XCTest
@testable import Snowman

// MARK: - The Testing Application Delegate

@objc(TestingAppDelegate)
class TestingAppDelegate: NSResponder, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ aNotification: Notification) {

        Snowman.log.turned = .off

        log.message("[\(type(of: self))].\(#function)")
        log.message("> The app's test bundle start point...", .info)

        // Common configuration

        log.message("> Ready with testing matter purpose...", .info)

        // AppOptions.removeAll()
    }
}
