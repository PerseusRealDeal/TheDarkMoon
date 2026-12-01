//
//  MVPPresenter.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in 7532 (19.11.2025).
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

// MARK: - Common MVP Business Logic (delegated)

class MVPPresenter {

    let darkModeObserver = DarkModeObserver()
    weak var view: MVPViewDelegate? // Weak reference to prevent retain cycles

    init(view: MVPViewDelegate) {
        self.view = view

        darkModeObserver.action = { _ in self.view?.makeUp() }

        AppGlobals.notificationCenter.addObserver(
            self,
            selector: #selector(self.localize),
            name: NSNotification.Name.languageSwitchedManuallyNotification,
            object: nil
        )
    }

    @objc private func localize() {
        view?.localize()
    }
}
