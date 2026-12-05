//
//  LanguageSwitcher.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7532.
//
//  Copyright © 7532 - 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7532 - 7535 PerseusRealDeal
//
//  The year starts from the creation of the World in the Star temple, a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

import Foundation

protocol Localizable {
    func localize()
}

extension Notification.Name {
    public static let languageSwitchedManuallyNotification =
    Notification.Name("languageSwitchedManuallyNotification")
}

extension String {

    static var bundle: Bundle?

    var localizedValue: String {

        guard
            let bundle = String.bundle
        else {
            return NSLocalizedString(self, comment: "")
        }

        return NSLocalizedString(self, tableName: nil, bundle: bundle, value: "", comment: "")
    }
}

public enum LanguageOption: Int, CustomStringConvertible {

    case system = 2
    case ru     = 1
    case en     = 0

    public var description: String {
        switch self {
        case .en:
            return "English"
        case .ru:
            return "Russian"
        case .system:
            return "System"
        }
    }

    public var code: String {
        switch self {
        case .en:
            return "en"
        case .ru:
            return "ru"
        case .system:
            return "system"
        }
    }
}

class LanguageSwitcher: NSObject {

    public static let shared: LanguageSwitcher = { return LanguageSwitcher() }()

    private override init() {
        super.init()

        // System language got changed: NSCurrentLocaleDidChangeNotification

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageChangedHandler(_:)),
            name: NSLocale.currentLocaleDidChangeNotification,
            object: nil
        )
    }

    @objc private func languageChangedHandler(_ notification: Notification) {
        log.text("[\(type(of: self))].\(#function)")

        // Relaunch the app

        guard let bundleID = Bundle.main.bundleIdentifier else { return }

        Process.launchedProcess(launchPath: "/usr/bin/open", arguments: ["-b", bundleID])
        app.terminate(self)
    }

    public var currentAppLanguage: String {

        if AppOptions.languageOption == .system {
            if let preferedLang = Locale.currentSystemLanguage?.language,
               ["en", "ru"].contains(String(preferedLang)) {
                return String(preferedLang)
            } else {
                return "en"
            }
        } else {
            return AppOptions.languageOption.code
        }
    }

    public static func switchLanguageIfNeeded(_ currentUserChoice: LanguageOption) {
        shared.switchLanguageIfNeeded(currentUserChoice)
    }

    public func switchLanguageIfNeeded(_ currentUserChoice: LanguageOption) {

        var switchToLanguage = ""

        if currentUserChoice == .system {
            if let preferedLang = Locale.currentSystemLanguage?.language,
                ["en", "ru"].contains(String(preferedLang)) {
                switchToLanguage = String(preferedLang)
            } else {
                switchToLanguage = "en"
            }
        } else {
            switchToLanguage = currentUserChoice.code
        }

        let switching = "chosen: \(currentUserChoice.code) required: \(switchToLanguage)"
        // log.text("[\(type(of: self))].\(#function) - \(switching)")

        // Update bundle for selected language
        guard let path = Bundle.main.path(forResource: switchToLanguage, ofType: "lproj")
        else { return }

        String.bundle = Bundle.init(path: path)

        // Refresh localization
        let nc = AppGlobals.notificationCenter
        nc.post(Notification.init(name: .languageSwitchedManuallyNotification))

        log.text("[\(type(of: self))].\(#function) \(switching) called", .notice)
    }
}
