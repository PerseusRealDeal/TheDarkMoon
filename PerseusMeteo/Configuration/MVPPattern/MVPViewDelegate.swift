//
//  MVPViewDelegate.swift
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

// MARK: - Common Delegating Communication

protocol MVPViewDelegate: AnyObject {
    func setupUI()
    func makeUp()
    func localize()
}
