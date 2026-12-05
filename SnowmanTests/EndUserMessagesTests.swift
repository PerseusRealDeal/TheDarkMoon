//
//  EndUserMessagesTests.swift
//  SnowmanTests
//
//  Created by Mikhail Zhigulin in 7535 (05.12.2026.)
//
//  Copyright © 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7535 PerseusRealDeal
//
//  The year starts from the creation of the World in the Star temple, a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//

import XCTest
@testable import Snowman

class EndUserMessagesTests: XCTestCase {

    // func test_zero() { XCTFail("Tests not yet implemented in \(type(of: self)).") }
    // func test_the_first_success() { XCTAssertTrue(true, "It's done!") }

    func test_end_user_message_translation() {

        // assert

        XCTAssertEqual("Coordinates update is required".localizedExpectation,
                       "Coordinates update is required".localizedValue)
        XCTAssertEqual("Location card is switched".localizedExpectation,
                       "Location card is switched".localizedValue)
        XCTAssertEqual("Location card is cleared".localizedExpectation,
                       "Location card is cleared".localizedValue)

        XCTAssertEqual("Favorites are limited".localizedExpectation,
                       "Favorites are limited".localizedValue)
        XCTAssertEqual("Removed from favorites".localizedExpectation,
                       "Removed from favorites".localizedValue)
        XCTAssertEqual("Added to favorites".localizedExpectation,
                       "Added to favorites".localizedValue)
        XCTAssertEqual("Exists in favorites".localizedExpectation,
                       "Exists in favorites".localizedValue)

        XCTAssertEqual("Location Name should be typed".localizedExpectation,
                       "Location Name should be typed".localizedValue)
        XCTAssertEqual("Auto requesting suggestions is on!".localizedExpectation,
                       "Auto requesting suggestions is on!".localizedValue)
        XCTAssertEqual("Current Location should be selected".localizedExpectation,
                       "Current Location should be selected".localizedValue)

        XCTAssertEqual("Current neither to add nor to remove!".localizedExpectation,
                       "Current neither to add nor to remove!".localizedValue)
        XCTAssertEqual("API key is either rejected or empty".localizedExpectation,
                       "API key is either rejected or empty".localizedValue)

        XCTAssertEqual("Incorrect URL".localizedExpectation,
                       "Incorrect URL".localizedValue)
        XCTAssertEqual("Cancelled call".localizedExpectation,
                       "Cancelled call".localizedValue)
        XCTAssertEqual("The Internet connection offline".localizedExpectation,
                       "The Internet connection offline".localizedValue)
        XCTAssertEqual("Timed out call".localizedExpectation,
                       "Timed out call".localizedValue)
        XCTAssertEqual("Status 404, not found".localizedExpectation,
                       "Status 404, not found".localizedValue)
        XCTAssertEqual("Empty data".localizedExpectation,
                       "Empty data".localizedValue)
        XCTAssertEqual("Failed Response StatusCode".localizedExpectation,
                       "Failed Response StatusCode".localizedValue)

        XCTAssertEqual("There are no suggestions received".localizedExpectation,
                       "There are no suggestions received".localizedValue)

        XCTAssertEqual("Incorrect Proxy Format".localizedExpectation,
                       "Incorrect Proxy Format".localizedValue)
    }
}
