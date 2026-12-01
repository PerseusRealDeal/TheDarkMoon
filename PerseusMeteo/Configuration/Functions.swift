//
//  Functions.swift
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

import AppKit

func quitTheApp() {
    app.terminate(appDelegate)
}

func openDefaultBrowser(string link: String) {

    guard let url = NSURL(string: link) as URL? else {
        log.text(#function, .error)
        return
    }

    _ = NSWorkspace.shared.open(url) ?
    log.text("\(#function) Default browser invoked") :
    log.text("\(#function) Default browser not invoked")

    log.text("\(#function) Called: \(link)", .info)
}

func loadCPLProfile(_ name: String) -> (status: Bool, info: String) {
    if let path = Bundle.main.url(forResource: name, withExtension: "json") {
        if log.loadConfig(path) {
            return (true, "CPL options successfully configured!")
        } else {
            return (false, "Failed to reset options!")
        }
    } else {
        return (false, "Failed to create URL!")
    }
}

func createDate(from date: String, format: String = "yyyy-MM-dd") -> Date? {

    let dateFormatter = DateFormatter()

    // dateFormatter.locale = Locale(identifier: "en_US_POSIX")
    // dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
    dateFormatter.dateFormat = format

    return dateFormatter.date(from: date)
}
