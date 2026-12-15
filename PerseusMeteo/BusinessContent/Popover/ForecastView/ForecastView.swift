//
//  ForecastView.swift, ForecastView.xib
//  PerseusMeteo
//
//  Created by Mikhail Zhigulin in 7532.
//
//  Copyright © 7532 — 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7532 — 7535 PerseusRealDeal
//
//  The year starts from the creation of the World in the Star temple, a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//
// swiftlint:disable file_length
//

import Cocoa

// TODO: This view should be redesigned, depends on mouse capabilities (native or not)

// TODO: Add current daily snowfall_sum, rain_sum (v0.7.0), Open-Meteo API.

@IBDesignable
class ForecastView: NSView {

    // MARK: Internals

    private let daysID = NSUserInterfaceItemIdentifier(rawValue: "ForecastDays")
    private let hoursID = NSUserInterfaceItemIdentifier(rawValue: "ForecastHours")

    // MARK: - View Data Source

    public let forecastReader = AppGlobals.forecastReader
    public var startProgressIndicator: Bool = false {
        didSet {
            if startProgressIndicator {
                indicator.isHidden = false
                indicator.startAnimation(nil)
            } else {
                indicator.isHidden = true
                indicator.stopAnimation(nil)
            }
        }
    }

    // MARK: - Outlets

    @IBOutlet private(set) var contentView: NSView!

    @IBOutlet private(set) weak var indicator: NSProgressIndicator!

    @IBOutlet private(set) weak var viewForecastDays: NSCollectionView!
    @IBOutlet private(set) weak var viewForecastHours: NSCollectionView!

    @IBOutlet private(set) weak var labelWeatherDescription: NSTextField!
    @IBOutlet private(set) weak var viewMeteoGroup: MeteoGroupView!

    @IBOutlet private(set) weak var viewSunriseIcon: NSImageView!
    @IBOutlet private(set) weak var viewSunsetIcon: NSImageView!
    @IBOutlet private(set) weak var viewMoonriseIcon: NSImageView!
    @IBOutlet private(set) weak var viewMoonsetIcon: NSImageView!

    @IBOutlet private(set) weak var labelSunriseTime: NSTextField!
    @IBOutlet private(set) weak var labelSunsetTime: NSTextField!
    @IBOutlet private(set) weak var labelMoonriseTime: NSTextField!
    @IBOutlet private(set) weak var labelMoonsetTime: NSTextField!

    @IBOutlet private(set) weak var labelUVIndexMax: NSTextField!
    @IBOutlet private(set) weak var labelMoonPhase: NSTextField!

    // MARK: - Initialization
/*
    override func viewWillDraw() {
        super.viewWillDraw()
        // log.text("[\(type(of: self))].\(#function)")
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        // log.text("[\(type(of: self))].\(#function)")
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // log.text("[\(type(of: self))].\(#function)")
    }
*/
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required public init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {

        log.text("[\(type(of: self))].\(#function)")

        // Create a new instance from *xib and reference it to contentView outlet.

        guard
            let className = type(of: self).className().components(separatedBy: ".").last,
            let nib = NSNib(nibNamed: className, bundle: Bundle(for: type(of: self)))
        else {
            let text = "[\(type(of: self))].\(#function) No nib loaded"
            log.text(text, .fault); fatalError(text)
        }

        // log.text("[\(type(of: self))].\(#function) \(className)")

        nib.instantiate(withOwner: self, topLevelObjects: nil)

        var newConstraints: [NSLayoutConstraint] = []

        for oldConstraint in contentView.constraints {

            let firstItem = oldConstraint.firstItem === contentView ?
            self : oldConstraint.firstItem

            let secondItem = oldConstraint.secondItem === contentView ?
            self : oldConstraint.secondItem

            newConstraints.append(
                NSLayoutConstraint(item: firstItem as Any,
                                   attribute: oldConstraint.firstAttribute,
                                   relatedBy: oldConstraint.relation,
                                   toItem: secondItem,
                                   attribute: oldConstraint.secondAttribute,
                                   multiplier: oldConstraint.multiplier,
                                   constant: oldConstraint.constant)
            )
        }

        for newView in contentView.subviews {
            self.addSubview(newView)
        }

        self.addConstraints(newConstraints)
    }

    // MARK: - Contract

    public func setupUI() {

        wantsLayer = true

        self.startProgressIndicator = false

        self.viewForecastDays.identifier = daysID
        self.viewForecastHours.identifier = hoursID

        self.viewForecastDays.dataSource = self
        self.viewForecastHours.dataSource = self

        self.viewForecastDays.delegate = self
        self.viewForecastHours.delegate = self

        self.viewForecastDays.wantsLayer = true
        self.viewForecastDays.backgroundColors = [NSColor.clear]

        self.viewForecastHours.wantsLayer = true
        self.viewForecastHours.backgroundColors = [NSColor.clear]

        viewMeteoGroup.applyFonts()
    }

    public func reloadData(saveSelection: Bool = false) {

        log.text("[\(type(of: self))].\(#function)")

        // dataSource.refresh()

        reloadDaysCollection(selectionSaved: saveSelection)
        reloadHoursCollection(selectionSaved: saveSelection)

        viewMeteoGroup.reload()
        refreshDailyForecastParams()

        showSpecialUIElementsIfRequired()
    }

    public func refreshDailyForecastParams() {

        let theForecastDays = forecastReader.forecastDays
        var theSelectedDay: ForecastDay

        if let daySelectedIndex = viewForecastDays.selectionIndexPaths.first {
            theSelectedDay = theForecastDays[daySelectedIndex.item]
        } else {
            theSelectedDay = theForecastDays[0]
        }

        let timeFormat = MeteoFactsDefaults.timeFormat

        // Sunrise and sunset

        viewSunriseIcon.toolTip = "Label: Sunrise".localizedValue
        viewSunsetIcon.toolTip = "Label: Sunset".localizedValue

        labelSunriseTime.stringValue = theSelectedDay.sunrise ?? timeFormat
        labelSunsetTime.stringValue = theSelectedDay.sunset ?? timeFormat

        // Moonrise and moonset

        viewMoonriseIcon.toolTip = "Label: Moonrise".localizedValue
        viewMoonsetIcon.toolTip = "Label: Moonset".localizedValue

        labelMoonriseTime.stringValue = theSelectedDay.moonrise ?? timeFormat
        labelMoonsetTime.stringValue = theSelectedDay.moonset ?? timeFormat

        // UV Index Max

        let uvindexmax = "Label: UV Index Max".localizedValue +
        " \(theSelectedDay.uvIndexMax ?? MeteoFactsDefaults.uvindex)"
        labelUVIndexMax.stringValue = uvindexmax

        // Moon Phase

        let moonphase = "Label: Moon Phase".localizedValue +
        " \(theSelectedDay.moonphase ?? MeteoFactsDefaults.moonphase)"
        labelMoonPhase.stringValue = moonphase

        log.text("[\(type(of: self))].\(#function) The daily forecast params refreshed")
    }

    public func selectTheFirstForecastDay() {

        let indexPath = IndexPath(item: 0, section: 0)
        let indexes: Set<IndexPath> = [indexPath]

        viewForecastDays.selectItems(at: indexes, scrollPosition: .top)

        self.refreshDailyForecastParams()

        // let logText = "[\(type(of: self))].\(#function) The first day selected"
        // log.text(logText)
    }

    // TODO: - Select the nearest hour to current hour automatically on data loaded event.
    public func selectTheNearestForrecastHour() {
        log.text("[\(type(of: self))].\(#function) The nearest hour selected", .notice)
    }

    public func selectTheFirstForecastHour() {

        let indexPath = IndexPath(item: 0, section: 0)
        let indexes: Set<IndexPath> = [indexPath]

        viewForecastHours.selectItems(at: indexes, scrollPosition: .left)
        let daySelected = viewForecastDays.selectionIndexPaths

        if !forecastReader.forecastDays.isEmpty {
            // log.text("[\(type(of: self))].\(#function) ForecastDays not empty")

            if !forecastReader.forecastDays[0].hours.isEmpty {
                // log.text("[\(type(of: self))].\(#function) Hours not empty")

                if let daySelectedIndex = daySelected.first {
                    let index = daySelectedIndex.item
                    let item = forecastReader.forecastDays[index].hours[0]

                    viewMeteoGroup.data = item.data
                    labelWeatherDescription.stringValue = item.weatherDescription
                } else {
                    let item = forecastReader.forecastDays[0].hours[0]

                    viewMeteoGroup.data = item.data
                    labelWeatherDescription.stringValue = item.weatherDescription
                }
            }
        }

        log.text("[\(type(of: self))].\(#function) The first hour selected", .notice)
    }

    // MARK: - Realization

    private func reloadDaysCollection(selectionSaved: Bool) {

        let paths = viewForecastDays.selectionIndexPaths

        viewForecastDays.reloadData()

        if selectionSaved {
            viewForecastDays.selectItems(at: paths, scrollPosition: .nearestHorizontalEdge)
        }

        log.text("[\(type(of: self))].\(#function) The days collection reloaded")
    }

    private func reloadHoursCollection(selectionSaved: Bool) {

        labelWeatherDescription.stringValue = MeteoFactsDefaults.weatherDescription

        guard viewForecastDays.selectionIndexPaths.first != nil else {

            viewForecastHours.reloadData()
            viewMeteoGroup.data = MeteoGroupData()

            return
        }

        let paths = viewForecastHours.selectionIndexPaths

        viewForecastHours.reloadData()

        if selectionSaved {
            viewForecastHours.selectItems(at: paths, scrollPosition: .nearestVerticalEdge)
        }

        // Reload selected item

        let indexDay = viewForecastDays.selectionIndexPaths.first
        let indexHour = paths.first

        if !forecastReader.forecastDays.isEmpty && indexDay != nil {
            // log.text("[\(type(of: self))].\(#function) forecastDays not empty")

            let dayItem = indexDay!.item

            if !forecastReader.forecastDays[dayItem].hours.isEmpty && indexHour != nil {
                // log.text("[\(type(of: self))].\(#function) hours not empty")

                let hourItem = indexHour!.item
                let item = forecastReader.forecastDays[dayItem].hours[hourItem]

                viewMeteoGroup.data = item.data
                labelWeatherDescription.stringValue = item.weatherDescription
            }
        }

        // viewMeteoGroup.reload()
        log.text("[\(type(of: self))].\(#function) The hours collection reloaded")
    }
}

// MARK: - NSCollectionViewDataSource, CREATING

extension ForecastView: NSCollectionViewDataSource {

    // MARK: - Count of Items

    func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection
        section: Int) -> Int {

        // log.text("[\(type(of: self))].\(#function) : \(dataSource.forecastDays.count)")

        // Amount of items in the Forecast Days collection.

        if collectionView.identifier == daysID {
            return forecastReader.forecastDays.count
        }

        // Amount of items in the Forecast Hours collection of the day selected.

        if collectionView.identifier == hoursID,
           forecastReader.forecastDays.isEmpty == false {

            if
                let selectedIndexPath = viewForecastDays.selectionIndexPaths.first,
                (selectedIndexPath as NSIndexPath).item != -1 {

                let theDay = forecastReader.forecastDays[
                    (selectedIndexPath as NSIndexPath).item
                ]

                return theDay.hours.count
            }
        }

        return 0
    }

    // MARK: - Create a new Item

    func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt
        indexPath: IndexPath) -> NSCollectionViewItem {

        // Create a new Forecast Day item

        if collectionView.identifier == daysID {

            // The day data.

            let index = (indexPath as NSIndexPath).item
            var data = forecastReader.forecastDays[index]

            // log.text("day \(index) : \(dataSource.forecastDays.count)")

            data.title = "\(index)"

            // The view for the day.

            let item = collectionView.makeItem(withIdentifier: NSUserInterfaceItemIdentifier(
                rawValue: ForecastDaysViewItem.description()), for: indexPath)
                as? ForecastDaysViewItem

            item?.data = data

            return (item) ?? ForecastDaysViewItem()
        }

        // Create a new Forecast Hour item

        if collectionView.identifier == hoursID,
           forecastReader.forecastDays.isEmpty == false {

            if
                let selectedIndexPath = viewForecastDays.selectionIndexPaths.first,
                (selectedIndexPath as NSIndexPath).item != -1 {

                // The day data.

                let day = forecastReader.forecastDays[(selectedIndexPath as NSIndexPath).item]

                // The hour of the day data.

                let index = (indexPath as NSIndexPath).item
                var data = day.hours[index]

                // log.text("hour \(index) : \(dataSource.forecastDays.count)")

                data.title = "\(index)"

                // The new view for the hour of the day.

                let item = collectionView.makeItem(withIdentifier:
                    NSUserInterfaceItemIdentifier(
                    rawValue: ForecastHoursViewItem.description()), for: indexPath)
                    as? ForecastHoursViewItem

                item?.data = data

                return (item) ?? ForecastHoursViewItem()
            }
        }

        return NSCollectionViewItem()
    }
}

// MARK: - NSCollectionViewDelegate, SELECTING

extension ForecastView: NSCollectionViewDelegate {

    func collectionView(_ collectionView: NSCollectionView,
                        didSelectItemsAt indexPaths: Set<IndexPath>) {

        // log.text("[\(type(of: self))].\(#function)", .debug, .standard)

        if collectionView.identifier == daysID {

            log.text("[\(type(of: self))].\(#function) \(daysID.rawValue)")

            viewMeteoGroup.data = MeteoGroupData()
            viewForecastHours.reloadData()

            self.selectTheFirstForecastHour()
            self.refreshDailyForecastParams()
        }

        if collectionView.identifier == hoursID {

            log.text("[\(type(of: self))].\(#function) \(hoursID.rawValue)")

            var hourDetails: ForecastHour?

            if
                let selectedIndexPath = viewForecastDays.selectionIndexPaths.first,
                !forecastReader.forecastDays.isEmpty,
                (selectedIndexPath as NSIndexPath).item != -1,
                let hourIndexPaths = indexPaths.first {

                let day = forecastReader.forecastDays[(selectedIndexPath as NSIndexPath).item]

                hourDetails = day.hours[(hourIndexPaths as NSIndexPath).item]
            }

            if let details = hourDetails {
                viewMeteoGroup.data = details.data
                labelWeatherDescription.stringValue = details.weatherDescription

            } else {
                labelWeatherDescription.stringValue = MeteoFactsDefaults.weatherDescription
                viewMeteoGroup.data = MeteoGroupData()
            }
        }
    }
}

// MARK: - DARK MODE

extension ForecastView {

    private func showSpecialUIElementsIfRequired() {

        // log.text("[\(type(of: self))].\(#function)", .debug, .standard)

        let whiteOrBlack: Color = DarkModeAgent.shared.style == .dark ? .white : .black

        if AppGlobals.forecast == nil {
            if AppOptions.currentMeteoProviderOption == .serviceOpenMeteo {

                self.labelSunriseTime.textColor = whiteOrBlack
                self.labelSunsetTime.textColor = whiteOrBlack
                self.labelMoonriseTime.textColor = whiteOrBlack
                self.labelMoonsetTime.textColor = whiteOrBlack

                self.labelUVIndexMax.textColor = whiteOrBlack
                self.labelMoonPhase.textColor = whiteOrBlack

            } else {

                self.labelSunriseTime.textColor = .perseusGray
                self.labelSunsetTime.textColor = .perseusGray
                self.labelMoonriseTime.textColor = .perseusGray
                self.labelMoonsetTime.textColor = .perseusGray

                self.labelUVIndexMax.textColor = .perseusGray
                self.labelMoonPhase.textColor = .perseusGray

            }
        } else if AppGlobals.forecast?.source == .serviceOpenMeteo {

            self.labelSunriseTime.textColor = whiteOrBlack
            self.labelSunsetTime.textColor = whiteOrBlack
            self.labelMoonriseTime.textColor = whiteOrBlack
            self.labelMoonsetTime.textColor = whiteOrBlack

            self.labelUVIndexMax.textColor = whiteOrBlack
            self.labelMoonPhase.textColor = whiteOrBlack

        } else {

            self.labelSunriseTime.textColor = .perseusGray
            self.labelSunsetTime.textColor = .perseusGray
            self.labelMoonriseTime.textColor = .perseusGray
            self.labelMoonsetTime.textColor = .perseusGray

            self.labelUVIndexMax.textColor = .perseusGray
            self.labelMoonPhase.textColor = .perseusGray

        }
    }

    public func makeup() {

        log.text("[\(type(of: self))].\(#function) DarkMode: \(DarkMode.style)")

        let isDarkModeInLight = DarkModeAgent.shared.style == .light

        let sunriseIconName = isDarkModeInLight ? "sunrise.fill" : "sunrise.dark"
        let sunsetIconName = isDarkModeInLight ? "sunset.fill" : "sunset.dark"
        let moonriseIconName = isDarkModeInLight ? "moonrise.fill" : "moonrise.dark"
        let moonsetIconName = isDarkModeInLight ? "moonset.fill" : "moonset.dark"

        viewSunriseIcon.image = NSImage(named: sunriseIconName)
        viewSunsetIcon.image = NSImage(named: sunsetIconName)
        viewMoonriseIcon.image = NSImage(named: moonriseIconName)
        viewMoonsetIcon.image = NSImage(named: moonsetIconName)

        if isHighSierra {
            self.appearance = LIGHT_APPEARANCE_DEFAULT_IN_USE
            let whiteOrBlack: Color = DarkModeAgent.shared.style == .dark ? .white : .black

            self.labelWeatherDescription.textColor = whiteOrBlack

            self.viewMeteoGroup.title1.textColor = whiteOrBlack
            self.viewMeteoGroup.value1.textColor = whiteOrBlack
            self.viewMeteoGroup.title2.textColor = whiteOrBlack
            self.viewMeteoGroup.value2.textColor = whiteOrBlack
            self.viewMeteoGroup.title3.textColor = whiteOrBlack
            self.viewMeteoGroup.value3.textColor = whiteOrBlack
            self.viewMeteoGroup.title4.textColor = whiteOrBlack
            self.viewMeteoGroup.value4.textColor = whiteOrBlack
            self.viewMeteoGroup.title5.textColor = whiteOrBlack
            self.viewMeteoGroup.value5.textColor = whiteOrBlack
            self.viewMeteoGroup.title6.textColor = whiteOrBlack
            self.viewMeteoGroup.value6.textColor = whiteOrBlack
            self.viewMeteoGroup.title7.textColor = whiteOrBlack
            self.viewMeteoGroup.value7.textColor = whiteOrBlack
            self.viewMeteoGroup.title8.textColor = whiteOrBlack
            self.viewMeteoGroup.value8.textColor = whiteOrBlack
            self.viewMeteoGroup.title9.textColor = whiteOrBlack
            self.viewMeteoGroup.value9.textColor = whiteOrBlack
        }

        showSpecialUIElementsIfRequired()
    }
}

// MARK: - LOCALIZATION

extension ForecastView {

    public func localize() {

        // log.text("[\(type(of: self))].\(#function)")

        forecastReader.refreshData()
        reloadData(saveSelection: true)
    }
}
