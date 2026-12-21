//
//  StatusMenusPresenter.swift
//  PerseusMeteo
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

import AppKit

public class StatusMenusPresenter {

    // MARK: - Internals

    private var customStatusMenusItemContent: CustomStatusButtonView?
    private let dataSource = AppGlobals.currentReader

    private var buttonWidth: CGFloat {
        return 78.0
    }

    private var titleTwo: String {
        return meteoParameter(AppOptions.statusMenusViewOptions.secondLine)
    }

    private var toolTip: String {
        let left = meteoParameter(AppOptions.statusMenusViewOptions.toolTipLeft)
        let right = meteoParameter(AppOptions.statusMenusViewOptions.toolTipRight)
        return "\(left), \(right)"
    }

    // MARK: - Popover for Status Menus Item

    public var statusItem: NSStatusItem?

    public var popover: NSPopover? {
        didSet {
            popover?.behavior = .transient
        }
    }

    // MARK: - Initialization

    init() {

        log.text("[\(type(of: self))].\(#function)", .info)

        // Language Observer
        AppGlobals.notificationCenter.addObserver(
            self,
            selector: #selector(localize),
            name: NSNotification.Name.languageSwitchedManuallyNotification,
            object: nil
        )

        // Options Observer
        AppGlobals.notificationCenter.addObserver(
            self,
            selector: #selector(refresh),
            name: NSNotification.Name.meteoDataOptionsNotification,
            object: nil
        )

        // Dark Mode Observer
        DarkModeAgent.register(stakeholder: self, selector: #selector(makeUp))

        // StatusMenus popover
        popover = NSPopover()

        // StatusMenus item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        // StatusMenusItem button
        guard let button = statusItem?.button else {
            log.text("[\(type(of: self))].\(#function) statusItem?.button is nil", .error)
            return
        }

        button.target = self
        button.action = #selector(buttonStatusItemTapped)

        refresh()
    }

    // MARK: - Contract

    public func reloadData() {
        log.text("[\(type(of: self))].\(#function)")
        refresh()
    }

    // MARK: - Internal Service

    @objc internal func buttonStatusItemTapped() {

        guard let popover = popover, let button = statusItem?.button else {
            return
        }

        if popover.isShown {
            popover.performClose(button)
            ContentCoordinator.shared.screenSelfie.close()
            ContentCoordinator.shared.screenOptions.close()
        } else {
            popover.contentViewController = ContentCoordinator.shared.screenPopover
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }

    @objc private func makeUp() {

        log.text("[\(type(of: self))].\(#function)")

        ContentCoordinator.shared.statusMenus.popover?.appearance =
        DarkModeAgent.shared.style == .light ? LIGHT_APPEARANCE_DEFAULT_IN_USE :
        DARK_APPEARANCE_DEFAULT_IN_USE

        updateWeatherConditionsImage()
    }

    @objc private func localize() {

        log.text("[\(type(of: self))].\(#function)")
        reset()
    }

    @objc private func refresh() {

        log.text("[\(type(of: self))].\(#function)")

        reConfigureViewStructureIfNeeded()
        reset()
    }

    private func reset() {

        log.text("[\(type(of: self))].\(#function)")

        updateWeatherConditionsImage()

        if AppOptions.statusMenusOption == false {
            if isLegacy || AppOptions.statusMenusViewOptions.twoLines == false {
                statusItem?.button?.title = "Product Name".localizedValue
            } else {
                customStatusMenusItemContent?.titleOne = "P2P".localizedValue
                customStatusMenusItemContent?.titleTwo = "Product Name".localizedValue
            }

            statusItem?.button?.toolTip = "P2P stands for Person to Person".localizedValue
            return
        }

        let temperature = dataSource.temperature

        if isLegacy || AppOptions.statusMenusViewOptions.twoLines == false {
            statusItem?.button?.title = temperature
        } else {
            customStatusMenusItemContent?.titleOne = temperature
            customStatusMenusItemContent?.titleTwo = self.titleTwo
        }

        statusItem?.button?.toolTip = self.toolTip
    }

    private func reConfigureViewStructureIfNeeded() {

        log.text("[\(type(of: self))].\(#function)")

        self.customStatusMenusItemContent?.removeFromSuperview()
        self.customStatusMenusItemContent = nil

        self.statusItem?.button?.image = nil
        self.statusItem?.button?.title = ""

        if // Add custom view for two line view structure
            isLegacy == false, AppOptions.statusMenusViewOptions.twoLines,
            let button = statusItem?.button {

            // Custom StatusMenusItem view
            let newFrame = CGRect(x: 0, y: 0, width: buttonWidth, height: button.frame.height)

            button.frame = newFrame
            customStatusMenusItemContent = CustomStatusButtonView(frame: newFrame)

            if let content = customStatusMenusItemContent {
                content.titleOneFontSize = 10
                content.titleTwoFontSize = 9

                button.addSubview(content)
            }
        }
    }

    private func legacySystemDarkMode() -> AppearanceStyle {

        if isHighSierra {
            return .light
        }

        if let systemStyle = UserDefaults.standard.string(forKey: "AppleInterfaceStyle") {
            if systemStyle.contains("Dark") {
                return .dark
            }
        }

        return .light
    }

    private func updateWeatherConditionsImage() {

        log.text("[\(type(of: self))].\(#function)")

        // Default Icon if statusMenusOption turned off

        if AppOptions.statusMenusOption == false {
            if isLegacy || AppOptions.statusMenusViewOptions.twoLines == false {
                statusItem?.button?.imagePosition = .imageLeading
                statusItem?.button?.image = NSImage(named: AppGlobals.theAppLogoImageName)
            } else {
                let icon = NSImage(named: AppGlobals.theAppLogoImageName)
                customStatusMenusItemContent?.image = icon
            }
            customStatusMenusItemContent?.image?.isTemplate = false
            return
        }

        // Otherwise find Icon Name out for Current Weather

        let isForLight = isLegacy ? (legacySystemDarkMode() == .light ? true : false) : false

        let iconName = dataSource.weatherIconName.symbolName(isLight: isForLight)
        let isIconAppLogo = iconName == AppGlobals.theAppLogoImageName

        let icon = NSImage(named: iconName)

        if ProcessInfo.processInfo.operatingSystemVersion.majorVersion == 11, !isIconAppLogo {
            // Runs strictly on macOS Big Sur (macOS 11.x.x)
            icon?.isTemplate = true
        }

        log.text("[\(type(of: self))].\(#function) iconName: \(iconName)")

        // Set Current Weather Icon Name up

        if let button = statusItem?.button, let resized = icon {
            resized.resizeProportionally(to: button.frame.height, padding: 4.0)
        }

        if isLegacy || AppOptions.statusMenusViewOptions.twoLines == false {
            statusItem?.button?.imagePosition = .imageLeading
            statusItem?.button?.image = icon

        } else {
            customStatusMenusItemContent?.image = icon
        }

        customStatusMenusItemContent?.image?.isTemplate = isIconAppLogo ? false : true
    }

    private func meteoParameter(_ parameter: MeteoParameter) -> String {
        switch parameter {
        case .feelsLike:
            return dataSource.temperatureFeelsLike
        case .direction:
            return dataSource.windDirection
        case .gust:
            return dataSource.windGusts
        case .wind:
            return dataSource.windSpeed
        case .visibility:
            return dataSource.visibility
        case .pressure:
            return dataSource.pressure
        case .humidity:
            return dataSource.humidity
        case .cloudiness:
            return dataSource.cloudiness
        }
    }
}
