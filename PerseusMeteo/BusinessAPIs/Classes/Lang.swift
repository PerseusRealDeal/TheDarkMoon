//
//  Lang.swift
//  TheDarkMoon
//
//  Created by Mikhail Zhigulin in in 7531.
//
//  Copyright © 7531 - 7535 Mikhail A. Zhigulin of Novosibirsk
//  Copyright © 7533 - 7535 PerseusRealDeal
//
//  The year starts from the creation of World in Star temple, according to a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

public struct Lang: RawRepresentable {

    public var rawValue: String
    public static let byDefault = Lang(rawValue: "")

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let en = Lang(rawValue: "en")
    public static let ru = Lang(rawValue: "ru")
}
