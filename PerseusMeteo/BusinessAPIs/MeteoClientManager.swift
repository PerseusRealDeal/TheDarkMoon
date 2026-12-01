//
//  MeteoClientManager.swift
//  PerseusMeteo
//
//  Created by Mikhail Zhigulin in 7532.
//
//  Copyright © 7532 - 7535 Mikhail Zhigulin of Novosibirsk
//  Copyright © 7532 - 7535 PerseusRealDeal
//
//  The year starts from the creation of World in Star temple, according to a Slavic calendar.
//  September, the 1st of Slavic year. For instance, "Sep 01, 2026" is the beginning of 7535.
//
//  See LICENSE for details. All rights reserved.
//
// swiftlint:disable file_length
//

import Cocoa

// swiftlint:disable:next type_body_length
public class MeteoClientManager {

    private var shouldUseProxy = false

    private let timeoutIntervalMeteoDataProxy = 60.0 // sec.
    private let timeoutIntervalMeteoData = 10.0 // sec.

    private let timeoutIntervalSuggestions = 5.0 // sec.

    private let requestAttemptsForMeteo = 3 // For both current and forecast.
    private let requestAttemtsForSuggestions = 2

    private var retriesCountCurrent = 0
    private var retriesCountForecast = 0
    private var retriesCountSuggestions = 0

    private var retrySearchSuggestions = ""

    private var isReadyToCall = false
    private var isReadyToCallForecast = false
    private var isReadyToGetSuggestions = false

    private var serviceCurrentOpenMeteo: PerseusNetworkClient?
    private var serviceForecastOpenMeteo: PerseusNetworkClient?
    private var serviceSuggestionsOpenMeteo: PerseusNetworkClient?

    private var serviceCurrentOpenWeather: PerseusNetworkClient?
    private var serviceForecastOpenWeather: PerseusNetworkClient?
    private var serviceSuggestionsOpenWeather: PerseusNetworkClient?

    private let countOpenMeteoForecastDays = 16
    private let countOpenWeatherForecastHours = 40

    // MARK: - Init

    init() {

        log.text("[\(type(of: self))].\(#function)", .info)

        configureSessions()

        AppGlobals.notificationCenter.addObserver(
            self,
            selector: #selector(proxyCredentialsChanged),
            name: NSNotification.Name.proxyCredentialsChangedNotification,
            object: nil
        )

        isReadyToCall = true
        isReadyToCallForecast = true
        isReadyToGetSuggestions = true
    }

    // MARK: - Configure

    private func configureSessions(_ proxyConfiguration: PerseusProxyLoginPassword? = nil) {

        var serverPort: PerseusProxyServerPort?
        var loginPassword: PerseusProxyLoginPassword?
        var useProxy = AppOptions.proxyOption

        if useProxyDebug,
           let debugServerPort = proxyServerPortDebug,
            let debugLoginPassword = proxyLoginPasswordDebug {
            serverPort = debugServerPort
            loginPassword = debugLoginPassword
            useProxy = true
        } else if useProxy,
                    let perseusServerPort = AppOptions.proxyServerPort,
                    !perseusServerPort.isEmpty {

            if let configuration = proxyConfiguration {
                loginPassword = configuration
            } else if let proxy = AppOptions.proxyLoginPassword {
                loginPassword = PerseusProxyLoginPassword(proxy)
            }

            serverPort = PerseusProxyServerPort(perseusServerPort)
        }

        shouldUseProxy = useProxy == false ? useProxyDebug : true

        var logText = "[\(type(of: self))].\(#function) " +
        "proxyOption: \(useProxy), proxyDebug: \(useProxyDebug) "

        logText += serverPort != nil ? "\(serverPort!.server):\(serverPort!.port)" : ""
        log.text(logText, .info)

        let session = serverPort == nil ?
        URLSession.shared : createProxySession(serverPort!, loginPassword)

        serviceCurrentOpenMeteo = PerseusNetworkClient(session, "CurrentOpenMeteo")
        serviceForecastOpenMeteo = PerseusNetworkClient(session, "ForecastOpenMeteo")
        serviceSuggestionsOpenMeteo = PerseusNetworkClient(session, "OpenMeteoSuggestions")

        serviceCurrentOpenWeather = PerseusNetworkClient(session, "CurrentOpenWeather")
        serviceForecastOpenWeather = PerseusNetworkClient(session, "ForecastOpenWeather")
        serviceSuggestionsOpenWeather = PerseusNetworkClient(session, "OpenWeatherSuggestions")

        serviceCurrentOpenMeteo?.responseHandler = handleCurrentOpenMeteo
        serviceForecastOpenMeteo?.responseHandler = handleForecastOpenMeteo
        serviceSuggestionsOpenMeteo?.responseHandler = handleSuggestionsOpenMeteo

        serviceCurrentOpenWeather?.responseHandler = handleCurrentOpenWeather
        serviceForecastOpenWeather?.responseHandler = handleForecastOpenWeather
        serviceSuggestionsOpenWeather?.responseHandler = handleSuggestionsOpenWeather
    }

    @objc private func proxyCredentialsChanged(notification: Notification) {

        var proxyCredentials: PerseusProxyLoginPassword?

        if let userInfo = notification.userInfo,
           let credentials = userInfo["credentials"] as? PerseusProxyLoginPassword {

            proxyCredentials = credentials
        }

        configureSessions(proxyCredentials)
    }

    private func createProxySession(_ serverPort: PerseusProxyServerPort,
                                    _ loginPassword: PerseusProxyLoginPassword?)
    -> URLSession {

        let configuration = URLSessionConfiguration.default
        var proxySettings: [AnyHashable: Any] = [

            // HTTP Proxy configuration
            kCFNetworkProxiesHTTPEnable: 1,               // 1 = True, 0 = False
            kCFNetworkProxiesHTTPProxy: serverPort.server,     // Proxy Server IP/Domain
            kCFNetworkProxiesHTTPPort: serverPort.port,        // Proxy Server Port

            // HTTPS Proxy configuration (optional but highly recommended)
            kCFNetworkProxiesHTTPSEnable: 1,
            kCFNetworkProxiesHTTPSProxy: serverPort.server,
            kCFNetworkProxiesHTTPSPort: serverPort.port

        ]

        // Credentials keys
        if let credentials = loginPassword,
           !credentials.login.isEmpty,
           !credentials.password.isEmpty {

            proxySettings[kCFProxyUsernameKey as String] = credentials.login
            proxySettings[kCFProxyPasswordKey as String] = credentials.password
        }

    /*
        let proxySettings: [AnyHashable: Any] = [
            "HTTPEnable": 1,
            "HTTPProxy": proxy.server,
            "HTTPPort": proxy.port,

            "HTTPSEnable": 1,
            "HTTPSProxy": proxy.server,
            "HTTPSPort": proxy.port
        ]
    */

        configuration.connectionProxyDictionary = proxySettings

        return URLSession(configuration: configuration)
    }

    // MARK: - Calls Cancellation

    public func cancellWeatherCall() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        serviceCurrentOpenMeteo?.cancell()
        serviceCurrentOpenWeather?.cancell()

        self.retriesCountCurrent = 0
        self.isReadyToCall = true

        // Stop animation indicator

        DispatchQueue.main.async {
            ContentCoordinator.stopCurrentProgressIndicator()
        }
    }

    public func cancellForecastCall() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        serviceForecastOpenMeteo?.cancell()
        serviceForecastOpenWeather?.cancell()

        self.retriesCountForecast = 0
        self.isReadyToCallForecast = true

        // Stop animation indicator

        DispatchQueue.main.async {
            ContentCoordinator.stopForecastProgressIndicator()
        }
    }

    public func cancellSuggestionsCall() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        serviceSuggestionsOpenMeteo?.cancell()
        serviceSuggestionsOpenWeather?.cancell()

        self.retrySearchSuggestions = ""
        self.retriesCountSuggestions = 0

        self.isReadyToGetSuggestions = true

        // Stop animation indicator

        DispatchQueue.main.async {
            ContentCoordinator.stopSuggestionsProgressIndicator()
        }
    }

    // MARK: - Fetching Current and Forecast Requests

    public func fetchCurrentOpenMeteo() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        guard isReadyToCall else {
            log.text("[\(type(of: self))].\(#function) \(isReadyToCall)", .notice)
            return
        }

        guard let point = AppGlobals.getLocationPoint() else {
            log.text("[\(type(of: self))].\(#function) Location is nil", .notice)
            return
        }

        isReadyToCall = false

        let lat = point.latitude.cut(.two).description
        let lon = point.longitude.cut(.two).description

        let urlStr = OpenMeteoAPI(lat: lat, lon: lon).urlString

        log.text("[\(type(of: self))].\(#function):\n\(urlStr)", .notice)

        do {
            ContentCoordinator.startCurrentProgressIndicator()

            if useOpenMeteoCurrentSample {
                handleCurrentOpenMeteo(response: .success(sampleOpenMeteoCurrent.jsonData))
                return
            }

            try serviceCurrentOpenMeteo?.call(
                urlString: urlStr,
                timeout:
                    shouldUseProxy ? timeoutIntervalMeteoDataProxy : timeoutIntervalMeteoData
            )
        } catch {

            log.text("[\(type(of: self))].\(#function) \(error)", .error)

            ContentCoordinator.stopCurrentProgressIndicator()

            isReadyToCall = true
        }
    }

    public func fetchCurrentOpenWeather() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        guard isReadyToCall else {
            log.text("[\(type(of: self))].\(#function) \(isReadyToCall)", .notice)
            return
        }

        guard let point = AppGlobals.getLocationPoint() else {
            log.text("[\(type(of: self))].\(#function) Location is nil", .notice)
            return
        }

        // let keyLoaded = AppOptions.keyOpenWeatherAPIOption ?? ""
        // let key = keyLoaded.isEmpty ? AppGlobals.keyOpenWeatherAPI : keyLoaded

        let keySaved = AppGlobals.theKeyOpenWeatherAPI
        let key = keySaved.isEmpty ? AppOptions.keyOpenWeatherAPIOption ?? "" : keySaved

        guard key.isEmpty == false else {
            let message = "API key is either rejected or empty".localizedValue
            log.text("[\(type(of: self))].\(#function) \(message)", .error)
            log.message(message, .notice, .custom, .enduser)
            return
        }

        isReadyToCall = false

        let lat = point.latitude.cut(.two).description
        let lon = point.longitude.cut(.two).description

        let lang = AppGlobals.languageSwitcher.currentAppLanguage
        let callDetails = OpenWeatherAPI(appid: key,
                                         lat: lat,
                                         lon: lon,
                                         lang: .init(rawValue: lang),
                                         mode: .json)

        let logText = "\(callDetails.urlString.replacingOccurrences(of: key, with: "###"))"
        log.text("[\(type(of: self))].\(#function):\n\(logText)", .notice)

        do {
            ContentCoordinator.startCurrentProgressIndicator()

            if useOpenWeatherMapCurrentSample {
                handleCurrentOpenWeather(response:
                        .success(sampleOpenWeatherMapCurrent.jsonData)
                )
                return
            }

            try serviceCurrentOpenWeather?.call(
                urlString: callDetails.urlString,
                timeout:
                    shouldUseProxy ? timeoutIntervalMeteoDataProxy : timeoutIntervalMeteoData
            )

        } catch {

            log.text("[\(type(of: self))].\(#function) \(error)", .error)

            ContentCoordinator.stopCurrentProgressIndicator()

            isReadyToCall = true
        }
    }

    public func fetchForecastOpenMeteo() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        guard isReadyToCallForecast else {
            log.text("[\(type(of: self))].\(#function) \(isReadyToCallForecast)", .notice)
            return
        }

        guard let point = AppGlobals.getLocationPoint() else {
            log.text("[\(type(of: self))].\(#function) Location is nil", .notice)
            return
        }

        let lat = point.latitude.cut(.two).description
        let lon = point.longitude.cut(.two).description

        let urlStr = OpenMeteoAPI(request: .forecast,
                                  lat: lat,
                                  lon: lon,
                                  days: countOpenMeteoForecastDays).urlString

        log.text("[\(type(of: self))].\(#function):\n\(urlStr)", .notice)

        isReadyToCallForecast = false

        do {
            ContentCoordinator.startForecastProgressIndicator()

            if useOpenMeteoForecastSample {
                handleForecastOpenMeteo(response: .success(sampleOpenMeteoForecast1.jsonData))
                return
            }

            try serviceForecastOpenMeteo?.call(
                urlString: urlStr,
                timeout:
                    shouldUseProxy ? timeoutIntervalMeteoDataProxy : timeoutIntervalMeteoData
            )
        } catch {

            log.text("[\(type(of: self))].\(#function) \(error)", .error)

            ContentCoordinator.stopForecastProgressIndicator()

            isReadyToCallForecast = true
        }
    }

    public func fetchForecastOpenWeather() {

        log.text("[\(type(of: self))].\(#function)", .notice)

        guard isReadyToCallForecast else {
            log.text("[\(type(of: self))].\(#function) \(isReadyToCallForecast)", .notice)
            return
        }

        guard let point = AppGlobals.getLocationPoint() else {
            log.text("[\(type(of: self))].\(#function) Location is nil", .notice)
            return
        }

        // let keyLoaded = AppOptions.keyOpenWeatherAPIOption ?? ""
        // let key = keyLoaded.isEmpty ? AppGlobals.keyOpenWeatherAPI : keyLoaded

        let keySaved = AppGlobals.theKeyOpenWeatherAPI
        let key = keySaved.isEmpty ? AppOptions.keyOpenWeatherAPIOption ?? "" : keySaved

        guard key.isEmpty == false else {
            let message = "API key is either rejected or empty".localizedValue
            log.text("[\(type(of: self))].\(#function) \(message)", .error)
            log.message(message, .notice, .custom, .enduser)
            return
        }

        isReadyToCallForecast = false

        let lat = point.latitude.cut(.two).description
        let lon = point.longitude.cut(.two).description

        let lang = AppGlobals.languageSwitcher.currentAppLanguage
        var callDetails = OpenWeatherAPI(appid: key,
                                         request: .forecast,
                                         lat: lat,
                                         lon: lon,
                                         lang: .init(rawValue: lang),
                                         mode: .json)
        callDetails.cnt = countOpenWeatherForecastHours

        let logText = "\(callDetails.urlString.replacingOccurrences(of: key, with: "###"))"
        log.text("[\(type(of: self))].\(#function):\n\(logText)", .notice)

        do {
            ContentCoordinator.startForecastProgressIndicator()

            if useOpenWeatherMapForecastSample {
                handleForecastOpenWeather(response:
                        .success(sampleOpenWeatherMapForecast40.jsonData)
                )
                return
            }

            try serviceForecastOpenWeather?.call(
                urlString: callDetails.urlString,
                timeout:
                    shouldUseProxy ? timeoutIntervalMeteoDataProxy : timeoutIntervalMeteoData
            )

        } catch {

            log.text("[\(type(of: self))].\(#function) \(error)", .error)

            ContentCoordinator.stopForecastProgressIndicator()

            isReadyToCallForecast = true
        }
    }

    // MARK: - Fetching Suggestions Requests

    public func fetchOpenMeteoSuggestions(_ search: String) {

        log.text("[\(type(of: self))].\(#function) \(search)", .notice)

        guard
            self.isReadyToGetSuggestions,
            search.isEmpty == false
        else {
            return
        }

        guard useOpenMeteoSuggestionsSample == false
        else {
            // Stop animation indicator
            ContentCoordinator.stopSuggestionsProgressIndicator()
            handleSuggestionsOpenMeteo(response: .success(sampleOpenMeteoSuggestions.jsonData))
            return
        }

        self.isReadyToGetSuggestions = false

        let name = search
        let limit = 5

        let lang = Lang(rawValue: AppGlobals.languageSwitcher.currentAppLanguage)

        let urlString = OpenMeteoAPI.directGeoCoding(city: name, count: limit, lang: lang)
        let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)

        log.text("[\(type(of: self))].\(#function):\n\(urlString)", .notice)

        var preparedURL: URL?

        if let url = URL(string: urlString) {
            preparedURL = url
        } else if let encodedString = encoded, let urlEncoded = URL(string: encodedString) {
            preparedURL = urlEncoded
        }

        guard let requestURL = preparedURL
        else {

            // WRONG: URL cann't be created at all
            log.text("[\(type(of: self))].\(#function) No URL prepared", .error)

            // stopAnimationIndicator
            ContentCoordinator.stopSuggestionsProgressIndicator()

            self.isReadyToGetSuggestions = true

            return
        }

        // startAnimationIndicator
        ContentCoordinator.startSuggestionsProgressIndicator()

        // request

        retrySearchSuggestions = search
        serviceSuggestionsOpenMeteo?.requestData(url: requestURL, timeoutIntervalSuggestions)
    }

    public func fetchOpenWeatherSuggestions(_ search: String) {

        log.text("[\(type(of: self))].\(#function)", .notice)

        guard
            self.isReadyToGetSuggestions,
            search.isEmpty == false
        else {
            return
        }

        guard useOpenWeatherSuggestionsSample == false
        else {
            // Stop animation indicator
            ContentCoordinator.stopSuggestionsProgressIndicator()
            handleSuggestionsOpenWeather(response:
                    .success(sampleOpenWeatherMapSuggestions.jsonData)
            )
            return
        }

        // let keyLoaded = AppOptions.keyOpenWeatherAPIOption ?? ""
        // let key = keyLoaded.isEmpty ? AppGlobals.keyOpenWeatherAPI : keyLoaded

        let keySaved = AppGlobals.theKeyOpenWeatherAPI
        let key = keySaved.isEmpty ? AppOptions.keyOpenWeatherAPIOption ?? "" : keySaved

        guard key.isEmpty == false
        else {
            let message = "API key is either rejected or empty".localizedValue
            log.text("[\(type(of: self))].\(#function) \(message)", .error)
            log.message(message, .notice, .custom, .enduser)
            return
        }

        self.isReadyToGetSuggestions = false

        let name = search
        let limit = 5

        let urlString = OpenWeatherAPI.directGeoCoding(city: name, limit: limit, appid: key)
        let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)

        let logText = "\n\(urlString.replacingOccurrences(of: key, with: "###"))"
        log.text("[\(type(of: self))].\(#function):\(logText)", .notice)

        var preparedURL: URL?

        if let url = URL(string: urlString) {
            preparedURL = url
        } else if let encodedString = encoded, let urlEncoded = URL(string: encodedString) {
            preparedURL = urlEncoded
        }

        guard let requestURL = preparedURL
        else {

            // WRONG: URL cann't be created at all
            log.text("[\(type(of: self))].\(#function) No URL prepared", .error)

            // stopAnimationIndicator
            ContentCoordinator.stopSuggestionsProgressIndicator()

            self.isReadyToGetSuggestions = true

            return
        }

        // startAnimationIndicator
        ContentCoordinator.startSuggestionsProgressIndicator()

        // request

        log.text(urlString.replacingOccurrences(of: key, with: "###"), .notice)

        retrySearchSuggestions = search
        serviceSuggestionsOpenWeather?.requestData(url: requestURL, timeoutIntervalSuggestions)
    }

    // MARK: - Handling Current and Forecast Responses

    private func handleCurrentOpenMeteo(response: Result<Data, PerseusNetworkClientError>) {

        log.text("[\(type(of: self))].\(#function)", .notice)

        // Stop animation indicator

        DispatchQueue.main.async {
            ContentCoordinator.stopCurrentProgressIndicator()
        }

        var meteoData: Data?
        var errorResponse: PerseusNetworkClientError?

        self.isReadyToCall = true

        switch response {
        case .success(let data):
            meteoData = data
        case .failure(let error):
            errorResponse = error
            log.text("[\(type(of: self))].\(#function) \(error)", .error)
        }

        if let error = errorResponse {

            log.message("\(error.endUserMessageLocalized)", .notice, .custom, .enduser)

            if error == .timedOut {
                if retriesCountCurrent < requestAttemptsForMeteo {

                    // Retry call current weather

                    retriesCountCurrent += 1

                    let text = "The Current Weather call retry attempt: \(retriesCountCurrent)"
                    log.text(text, .notice)

                    DispatchQueue.main.async {
                        self.fetchCurrentOpenMeteo()
                    }
                } else {
                    retriesCountCurrent = 0
                }

                return
            }

            retriesCountCurrent = 0

            return
        }

        guard let data = meteoData else {
            let text = "[\(type(of: self))].\(#function)"
            log.text(text + " meteoData should not be nil", .fault)
            return
        }

        refreshCurrentCommand(data, provider: .serviceOpenMeteo)
    }

    private func handleCurrentOpenWeather(response: Result<Data, PerseusNetworkClientError>) {

        log.text("[\(type(of: self))].\(#function)", .notice)

        // Stop animation indicator

        DispatchQueue.main.async {
            ContentCoordinator.stopCurrentProgressIndicator()
        }

        var meteoData: Data?
        var errorResponse: PerseusNetworkClientError?

        self.isReadyToCall = true

        switch response {
        case .success(let data):
            meteoData = data
        case .failure(let error):
            errorResponse = error
            log.text("[\(type(of: self))].\(#function) \(error)", .error)
        }

        if let error = errorResponse {

            log.message("\(error.endUserMessageLocalized)", .notice, .custom, .enduser)

            if error == .timedOut {
                if retriesCountCurrent < requestAttemptsForMeteo {

                    // Retry call current weather

                    retriesCountCurrent += 1

                    let text = "The Current Weather call retry attempt: \(retriesCountCurrent)"
                    log.text(text, .notice)

                    DispatchQueue.main.async {
                        self.fetchCurrentOpenWeather()
                    }
                } else {
                    retriesCountCurrent = 0
                }

                return
            }

            retriesCountCurrent = 0

            return
        }

        guard let data = meteoData else {
            let text = "[\(type(of: self))].\(#function)"
            log.text(text + " meteoData should not be nil", .fault)
            return
        }

        refreshCurrentCommand(data, provider: .serviceOpenWeatherMap)
    }

    private func handleForecastOpenMeteo(response: Result<Data, PerseusNetworkClientError>) {

        log.text("[\(type(of: self))].\(#function)", .notice)

        // Stop animation indicator

        DispatchQueue.main.async {
            ContentCoordinator.stopForecastProgressIndicator()
        }

        var meteoData: Data?
        var errorResponse: PerseusNetworkClientError?

        self.isReadyToCallForecast = true

        switch response {
        case .success(let data):
            meteoData = data
        case .failure(let error):
            errorResponse = error
            log.text("[\(type(of: self))].\(#function) \(error)", .error)
        }

        if let error = errorResponse {

            log.message("\(error.endUserMessageLocalized)", .notice, .custom, .enduser)

            if error == .timedOut {
                if retriesCountForecast < requestAttemptsForMeteo {

                    // Retry call forecast

                    retriesCountForecast += 1

                    let text = "The Forecast call retry attempt: \(self.retriesCountForecast)"
                    log.text(text, .notice)

                    DispatchQueue.main.async {
                        self.fetchForecastOpenMeteo()
                    }
                } else {
                    retriesCountForecast = 0
                }

                return
            }

            retriesCountForecast = 0

            return
        }

        guard let data = meteoData else {
            let text = "[\(type(of: self))].\(#function)"
            log.text(text + " meteoData should not be nil", .fault)
            return
        }

        refreshForecastCommand(data, provider: .serviceOpenMeteo)
    }

    private func handleForecastOpenWeather(response: Result<Data, PerseusNetworkClientError>) {

        log.text("[\(type(of: self))].\(#function)", .notice)

        // Stop animation indicator

        DispatchQueue.main.async {
            ContentCoordinator.stopForecastProgressIndicator()
        }

        var meteoData: Data?
        var errorResponse: PerseusNetworkClientError?

        self.isReadyToCallForecast = true

        switch response {
        case .success(let data):
            meteoData = data
        case .failure(let error):
            errorResponse = error
            log.text("[\(type(of: self))].\(#function) \(error)", .error)
        }

        if let error = errorResponse {

            log.message("\(error.endUserMessageLocalized)", .notice, .custom, .enduser)

            if error == .timedOut {
                if retriesCountForecast < requestAttemptsForMeteo {

                    // Retry call forecast

                    retriesCountForecast += 1

                    let text = "The Forecast call retry attempt: \(self.retriesCountForecast)"
                    log.text(text, .notice)

                    DispatchQueue.main.async {
                        self.fetchForecastOpenWeather()
                    }
                } else {
                    retriesCountForecast = 0
                }

                return
            }

            retriesCountForecast = 0

            return
        }

        guard let data = meteoData else {
            let text = "[\(type(of: self))].\(#function)"
            log.text(text + " meteoData should not be nil", .fault)
            return
        }

        refreshForecastCommand(data, provider: .serviceOpenWeatherMap)
    }

    // MARK: - Handling Suggestions Responses

    private func handleSuggestionsOpenMeteo(response: Result<Data,
                                            PerseusNetworkClientError>) {
        DispatchQueue.main.async {

            log.text("[\(type(of: self))].\(#function)", .notice)

            // Stop animation indicator

            ContentCoordinator.stopSuggestionsProgressIndicator()

            self.isReadyToGetSuggestions = true

            var suggestions: Data?
            var errorResponse: PerseusNetworkClientError?

            switch response {
            case .success(let data):
                suggestions = data
            case .failure(let error):
                errorResponse = error
                log.text("[\(type(of: self))].\(#function) \(error)", .error)
            }

            if let error = errorResponse {

                log.message("\(error.endUserMessageLocalized)", .notice, .custom, .enduser)

                if error == .timedOut {
                    if self.retriesCountSuggestions < self.requestAttemtsForSuggestions {

                        // Retry call suggestions

                        self.retriesCountSuggestions += 1

                        let text = "The Suggestions call retry attempt"
                        log.text(text + ": \(self.retriesCountSuggestions)", .notice)

                        DispatchQueue.main.async {
                            self.fetchOpenMeteoSuggestions(self.retrySearchSuggestions)
                        }
                    } else {
                        self.retrySearchSuggestions = ""
                        self.retriesCountSuggestions = 0
                    }

                    return
                }

                self.retrySearchSuggestions = ""
                self.retriesCountSuggestions = 0

                return
            }

            guard let data = suggestions else {
                let text = "[\(type(of: self))].\(#function)"
                log.text(text + " data should not be nil", .fault)
                return
            }

            let logText = "Open-Meteo Suggestions:\n\(data.prettyPrinted ?? "")"
            log.text(logText, .info)

            self.refreshOpenMeteoSuggestionsCommand(data)
        }
    }

    private func handleSuggestionsOpenWeather(response: Result<Data,
                                              PerseusNetworkClientError>) {
        DispatchQueue.main.async {

            log.text("[\(type(of: self))].\(#function)", .notice)

            // Stop animation indicator

            ContentCoordinator.stopSuggestionsProgressIndicator()

            self.isReadyToGetSuggestions = true

            var suggestions: Data?
            var errorResponse: PerseusNetworkClientError?

            switch response {
            case .success(let data):
                suggestions = data
            case .failure(let error):
                errorResponse = error
                log.text("[\(type(of: self))].\(#function) \(error)", .error)
            }

            if let error = errorResponse {

                log.message("\(error.endUserMessageLocalized)", .notice, .custom, .enduser)

                if error == .timedOut {
                    if self.retriesCountSuggestions < self.requestAttemtsForSuggestions {

                        // Retry call suggestions

                        self.retriesCountSuggestions += 1

                        let text = "The Suggestions call retry attempt"
                        log.text(text + ": \(self.retriesCountSuggestions)", .notice)

                        DispatchQueue.main.async {
                            self.fetchOpenWeatherSuggestions(self.retrySearchSuggestions)
                        }
                    } else {
                        self.retrySearchSuggestions = ""
                        self.retriesCountSuggestions = 0
                    }

                    return
                }

                self.retrySearchSuggestions = ""
                self.retriesCountSuggestions = 0

                return
            }

            guard let data = suggestions else {
                let text = "[\(type(of: self))].\(#function)"
                log.text(text + " data should not be nil", .fault)
                return
            }

            let logText = "OpenWeatherMap Suggestions:\n\(data.prettyPrinted ?? "")"
            log.text(logText, .info)

            self.refreshOpenWeatherSuggestionsCommand(data)
        }
    }

    // MARK: - Refreshing UI data Commands

    private func refreshCurrentCommand(_ data: Data, provider: MeteoProvider) {

        log.text("[\(type(of: self))].\(#function)")

        AppGlobals.weather = (data, provider)

        DispatchQueue.main.async {

            ContentCoordinator.stopCurrentProgressIndicator()

            ContentCoordinator.shared.screenPopover.reloadWeatherData()
            ContentCoordinator.shared.statusMenus.reloadData()

            self.isReadyToCall = true
        }
    }

    private func refreshForecastCommand(_ data: Data, provider: MeteoProvider) {

        log.text("[\(type(of: self))].\(#function)")

        AppGlobals.forecast = (data, provider)

        DispatchQueue.main.async {

            ContentCoordinator.stopForecastProgressIndicator()
            ContentCoordinator.shared.screenPopover.reloadForecastData()

            self.isReadyToCallForecast = true
        }
    }

    private func refreshOpenMeteoSuggestionsCommand(_ data: Data) {

        log.text("[\(type(of: self))].\(#function)")

        guard data.isEmpty == false else { return }

        DispatchQueue.main.async {

            let suggestions: [Location]? = suggestionsOpenMeteo(json: data)

            guard
                let suggestions = suggestions,
                let viewLocation = ContentCoordinator.shared.screenPopover.viewLocation
            else {
                return
            }

            if suggestions.isEmpty {
                let message = "There are no suggestions received".localizedValue
                log.message(message, .notice, .custom, .enduser)
            }

            viewLocation.viewSuggestions.suggestionsArray = suggestions

            viewLocation.constraintViewSuggestionsHeight?.constant =
            viewLocation.viewSuggestions.heightCalculated

            viewLocation.collectionSuggestions?.reloadData()
            viewLocation.hideControlsIfLegacy()

            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.5
                viewLocation.viewSuggestions.animator().alphaValue = 1.0
            }, completionHandler: nil)

            self.isReadyToGetSuggestions = true
        }
    }

    private func refreshOpenWeatherSuggestionsCommand(_ data: Data) {

        log.text("[\(type(of: self))].\(#function)")

        guard data.isEmpty == false else { return }

        DispatchQueue.main.async {

            let suggestions: [Location]? = suggestionsOpenWeather(json: data)

            guard
                let suggestions = suggestions,
                let viewLocation = ContentCoordinator.shared.screenPopover.viewLocation
            else {
                return
            }

            if suggestions.isEmpty {
                let message = "There are no suggestions received".localizedValue
                log.message(message, .notice, .custom, .enduser)
            }

            viewLocation.viewSuggestions.suggestionsArray = suggestions

            viewLocation.constraintViewSuggestionsHeight?.constant =
            viewLocation.viewSuggestions.heightCalculated

            viewLocation.collectionSuggestions?.reloadData()
            viewLocation.hideControlsIfLegacy()

            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.5
                viewLocation.viewSuggestions.animator().alphaValue = 1.0
            }, completionHandler: nil)

            self.isReadyToGetSuggestions = true
        }
    }
}
