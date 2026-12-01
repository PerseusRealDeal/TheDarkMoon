//
//  OptionsLocalizationTests.swift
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
//  Before start unit tests, make sure that previous app's installation is removed.
//

import XCTest
@testable import Snowman

class OptionsLocalizationTests: XCTestCase {

    private var windowController: OptionsWindowController!
    private var sut: OptionsViewController!

    override func setUp() {
        super.setUp()

        windowController = OptionsWindowController.storyboardInstance()
        sut = windowController.contentViewController as? OptionsViewController
    }

    // func test_zero() { XCTFail("Tests not yet implemented in \(type(of: self)).") }
    // func test_the_first_success() { XCTAssertTrue(true, "It's done!") }

    func test_Localization_of_OptionsScreen() {

        // arrange

        sut.loadView()
        sut.localize()

        // assert

        let name = "Product Name".localizedValue
        let title = "Title: Options Screen".localizedValue
        let version = AppGlobals.theAppVersionLocalized

        let expected = name + " — " + title + ". " + version

        XCTAssertEqual(sut.view.window?.title, expected)

        let theAppOptions = "Section: App Options".localizedValue
        XCTAssertEqual(sut.boxAppOptions.title, theAppOptions + ":")

        XCTAssertEqual(sut.labelDarkMode.stringValue, "Option: Dark Mode".localizedValue)
        XCTAssertEqual(sut.labelLanguage.stringValue, "Option: Language".localizedValue)
        XCTAssertEqual(sut.labelTimeFormat.stringValue, "Option: Time Format".localizedValue)

        let meteoOptions = "Section: Meteo Options".localizedValue
        XCTAssertEqual(sut.boxWeatherOptions.title, meteoOptions + ":")

        XCTAssertEqual(sut.labelTemperature.stringValue, "Option: Temperature".localizedValue)
        XCTAssertEqual(sut.labelWindSpeed.stringValue, "Option: Wind Speed".localizedValue)
        XCTAssertEqual(sut.labelPressure.stringValue, "Option: Pressure".localizedValue)
        XCTAssertEqual(sut.labelDistance.stringValue, "Option: Distance".localizedValue)

        XCTAssertEqual(sut.labelPressure.stringValue, "Option: Pressure".localizedValue)
        XCTAssertEqual(sut.labelDistance.stringValue, "Option: Distance".localizedValue)

        let specialOptions = "Section: Special Options".localizedValue
        XCTAssertEqual(sut.boxSpecialOptions.title, specialOptions + ":")

        let labelKey = "Option: OpenWeather Key".localizedValue
        XCTAssertEqual(sut.labelOpenWeatherKey.stringValue, labelKey)

        XCTAssertEqual(sut.labelCurrentWeatherStatusMenus.stringValue,
                       "Option: CurrentWeatherStatusMenus".localizedValue)

        let labelStatusMenusUpdate = "Option: StatusMenus Update".localizedValue + ":"
        XCTAssertEqual(sut.labelStatusMenusUpdate.stringValue, labelStatusMenusUpdate)

        XCTAssertEqual(sut.labelStatusMenus.stringValue,
                       "Option: StatusMenusView".localizedValue)
        XCTAssertEqual(sut.checkBoxCurrentWeatherStatusMenus.title,
                       "Button: CheckBox StatusMenus".localizedValue)
        XCTAssertEqual(sut.checkBoxTwoLines.title,
                       "Button: CheckBox TwoLines".localizedValue)
        XCTAssertEqual(sut.labelSecondLine.stringValue,
                       "Option: SecondLine".localizedValue + ":")
        XCTAssertEqual(sut.labelToolTip.stringValue,
                       "Option: ToolTip".localizedValue + ":")

        XCTAssertEqual(sut.buttonInfo.toolTip, "Button: TwoLines Info".localizedValue)
        XCTAssertEqual(sut.buttonClose.title, "Button: Close".localizedValue)
    }

    func test_Localization_of_OptionsScreen_controlOpenWeatherKey() {

        // arrange

        sut.loadView()
        sut.textFieldOpenWeatherKey.isEditable = false

        sut.localize()

        // assert

        XCTAssertEqual(sut.textFieldOpenWeatherKey.placeholderString,
                       "OpenWeather: Hidden".localizedValue)
        XCTAssertEqual(sut.buttonUnlockOpenWeatherKey.title, "Button: Unlock".localizedValue)

        sut.textFieldOpenWeatherKey.isEditable = true
        sut.localize()

        XCTAssertEqual(sut.textFieldOpenWeatherKey.placeholderString,
                       "OpenWeather: Editable".localizedValue)
        XCTAssertEqual(sut.buttonUnlockOpenWeatherKey.title, "Button: Lock".localizedValue)
    }

    func test_Localization_of_OptionsScreen_controlDarkMode() {

        // arrange

        sut.loadView()
        sut.localize()

        // assert

        XCTAssertEqual(sut.controlDarkMode.label(forSegment: 0), "Unit: Light".localizedValue)
        XCTAssertEqual(sut.controlDarkMode.label(forSegment: 1), "Unit: Dark".localizedValue)
        XCTAssertEqual(sut.controlDarkMode.label(forSegment: 2), "Unit: System".localizedValue)
    }

    func test_Localization_of_OptionsScreen_controlLanguage() {

        // arrange

        sut.loadView()
        sut.localize()

        // assert

        XCTAssertEqual(sut.controlLanguage.label(forSegment: 2),
                       "Unit: System".localizedValue)
        XCTAssertEqual(sut.controlLanguage.label(forSegment: 1),
                       "Unit: Russian".localizedValue)
        XCTAssertEqual(sut.controlLanguage.label(forSegment: 0),
                       "Unit: English".localizedValue)
    }

    func test_Localization_of_OptionsScreen_controlTimeFormat() {

        // arrange

        sut.loadView()
        sut.localize()

        // assert

        XCTAssertEqual(sut.controlTimeFormat.label(forSegment: 0),
                       "Unit: 24-hour".localizedValue)
        XCTAssertEqual(sut.controlTimeFormat.label(forSegment: 1),
                       "Unit: 12-hour".localizedValue)
        XCTAssertEqual(sut.controlTimeFormat.label(forSegment: 2),
                       "Unit: System".localizedValue)
    }

    func test_Localization_of_OptionsScreen_controlTemperature() {

        // arrange

        sut.loadView()
        sut.localize()

        // assert

        XCTAssertEqual(sut.controlTemperature.label(forSegment: 0),
                       "Unit: Kelvin".localizedValue + " K")
        XCTAssertEqual(sut.controlTemperature.label(forSegment: 1),
                       "Unit: Celsius".localizedValue + " °C")
        XCTAssertEqual(sut.controlTemperature.label(forSegment: 2),
                       "Unit: Fahrenheit".localizedValue + " °F")
    }

    func test_Localization_of_OptionsScreen_controlWindSpeed() {

        // arrange

        sut.loadView()
        sut.localize()

        // assert

        XCTAssertEqual(sut.controlWindSpeed.label(forSegment: 0),
                       "Unit: m/s long".localizedValue)
        XCTAssertEqual(sut.controlWindSpeed.label(forSegment: 1),
                       "Unit: km/h long".localizedValue)
        XCTAssertEqual(sut.controlWindSpeed.label(forSegment: 2),
                       "Unit: mph long".localizedValue)
    }

    func test_Localization_of_OptionsScreen_controlPressure() {

        // arrange

        sut.loadView()
        sut.localize()

        // assert

        XCTAssertEqual(sut.controlPressure.label(forSegment: 0), "Unit: hPa".localizedValue)
        XCTAssertEqual(sut.controlPressure.label(forSegment: 1), "Unit: mmHg".localizedValue)
        XCTAssertEqual(sut.controlPressure.label(forSegment: 2), "Unit: mb".localizedValue)
    }

    func test_Localization_of_OptionsScreen_controlDistance() {

        // arrange

        sut.loadView()
        sut.localize()

        // assert

        XCTAssertEqual(sut.controlDistance.label(forSegment: 0),
                       "Unit: Kilometre long".localizedValue)
        XCTAssertEqual(sut.controlDistance.label(forSegment: 1),
                       "Unit: Mile long".localizedValue)
    }
}
