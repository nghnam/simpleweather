import Foundation
import Combine

@MainActor
final class WeatherStore: ObservableObject {
    @Published var query: String = ""
    @Published var searchResults: [GeoCity] = []
    @Published var weather: WeatherSnapshot?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var unit: TemperatureUnit {
        didSet {
            UserDefaults.standard.set(unit.rawValue, forKey: Keys.unit)
            Task { await refreshIfNeeded(force: true) }
        }
    }

    private var selectedCity: GeoCity? {
        didSet { saveSelectedCity() }
    }
    private var searchTask: Task<Void, Never>?
    private var refreshTask: Task<Void, Never>?
    private var lastRefresh: Date?

    init() {
        let savedUnit = UserDefaults.standard.string(forKey: Keys.unit)
        self.unit = TemperatureUnit(rawValue: savedUnit ?? "") ?? .celsius
        if let savedCity = Self.loadSelectedCity() {
            selectedCity = savedCity
            query = savedCity.displayName
        }
        startAutoRefresh()
    }

    var menuBarTitle: String {
        guard let weather else { return "Weather" }
        return "\(weather.temperatureText) \(weather.locationShort)"
    }

    var menuBarSymbolName: String {
        guard let icon = weather?.iconCode else { return "cloud.sun" }
        return Self.symbolName(for: icon)
    }

    var nextHourlyForecasts: [HourlyForecast] {
        guard let weather else { return [] }
        let now = Date()
        let upcoming = weather.hourly
            .filter { $0.time >= now }
            .sorted { $0.time < $1.time }
        if !upcoming.isEmpty {
            return Array(upcoming.prefix(12))
        }
        return Array(weather.hourly.sorted { $0.time < $1.time }.prefix(12))
    }

    func search(for newQuery: String) {
        let trimmed = newQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        searchTask?.cancel()
        errorMessage = nil
        guard trimmed.count >= 2 else {
            searchResults = []
            return
        }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            do {
                let results = try await WeatherService.searchCities(query: trimmed, limit: 8)
                if trimmed == query.trimmingCharacters(in: .whitespacesAndNewlines) {
                    searchResults = results
                }
            } catch {
                if !Task.isCancelled {
                    errorMessage = "City search failed. Try again."
                }
            }
        }
    }

    func select(_ city: GeoCity) {
        selectedCity = city
        query = city.displayName
        searchResults = []
        startAutoRefresh()
        Task { await refreshIfNeeded(force: true) }
    }

    func selectFirstResult() {
        guard let first = searchResults.first else { return }
        select(first)
    }

    func refreshIfNeeded(force: Bool = false) async {
        guard let city = selectedCity else { return }
        if !force, let lastRefresh, Date().timeIntervalSince(lastRefresh) < 900 {
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let snapshot = try await WeatherService.fetchWeather(for: city, unit: unit)
            weather = snapshot
            lastRefresh = Date()
        } catch {
            errorMessage = "Weather update failed."
        }
        isLoading = false
    }

    private func startAutoRefresh() {
        refreshTask?.cancel()
        guard selectedCity != nil else { return }
        refreshTask = Task { [weak self] in
            while let self, !Task.isCancelled {
                await self.refreshIfNeeded(force: true)
                try? await Task.sleep(nanoseconds: 900_000_000_000)
            }
        }
    }

    private func saveSelectedCity() {
        guard let selectedCity else {
            UserDefaults.standard.removeObject(forKey: Keys.city)
            return
        }
        do {
            let data = try JSONEncoder().encode(selectedCity)
            UserDefaults.standard.set(data, forKey: Keys.city)
        } catch {
            UserDefaults.standard.removeObject(forKey: Keys.city)
        }
    }

    private static func loadSelectedCity() -> GeoCity? {
        guard let data = UserDefaults.standard.data(forKey: Keys.city) else { return nil }
        return try? JSONDecoder().decode(GeoCity.self, from: data)
    }

    private static func symbolName(for iconCode: String) -> String {
        switch iconCode {
        case "01d": return "sun.max"
        case "01n": return "moon.stars"
        case "02d": return "cloud.sun"
        case "02n": return "cloud.moon"
        case "03d", "03n": return "cloud"
        case "04d", "04n": return "smoke"
        case "09d", "09n": return "cloud.drizzle"
        case "10d": return "cloud.sun.rain"
        case "10n": return "cloud.moon.rain"
        case "11d", "11n": return "cloud.bolt"
        case "13d", "13n": return "snowflake"
        case "50d", "50n": return "cloud.fog"
        default: return "cloud.sun"
        }
    }

    private enum Keys {
        static let unit = "simpleweather.unit"
        static let city = "simpleweather.city"
    }
}
