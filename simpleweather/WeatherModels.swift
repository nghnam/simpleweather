import Foundation

struct GeoCity: Identifiable, Codable, Hashable {
    let name: String
    let lat: Double
    let lon: Double
    let country: String
    let state: String?
    let countryCode: String?

    var id: String {
        "\(name)-\(state ?? "")-\(country)-\(lat)-\(lon)"
    }

    var displayName: String {
        var parts = [name]
        if let state, !state.isEmpty {
            parts.append(state)
        }
        parts.append(country)
        return parts.joined(separator: ", ")
    }

    enum CodingKeys: String, CodingKey {
        case name
        case lat = "latitude"
        case lon = "longitude"
        case country
        case state = "admin1"
        case countryCode = "country_code"
    }
}

enum TemperatureUnit: String, CaseIterable, Identifiable, Codable {
    case celsius
    case fahrenheit

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .celsius:
            return "C"
        case .fahrenheit:
            return "F"
        }
    }

    var apiValue: String {
        switch self {
        case .celsius:
            return "celsius"
        case .fahrenheit:
            return "fahrenheit"
        }
    }

    var symbol: String {
        switch self {
        case .celsius:
            return "°C"
        case .fahrenheit:
            return "°F"
        }
    }
}

struct HourlyForecast: Identifiable, Equatable, Codable {
    let time: Date
    let temperature: Double
    let weatherCode: Int

    var id: Date { time }
}

struct WeatherSnapshot: Equatable, Codable {
    let location: String
    let temperature: Double
    let summary: String
    let iconCode: String
    let updatedAt: Date
    let unit: TemperatureUnit
    let hourly: [HourlyForecast]
    let timeZoneIdentifier: String
    let isDay: Bool

    var temperatureText: String {
        let rounded = Int(temperature.rounded())
        return "\(rounded)\(unit.symbol)"
    }

    var locationShort: String {
        location.split(separator: ",").first.map(String.init) ?? location
    }
}

struct GeocodingResponse: Decodable {
    let results: [GeoCity]?
}

struct ForecastResponse: Decodable {
    struct Current: Decodable {
        let temperature_2m: Double
        let weather_code: Int
        let is_day: Int?
    }

    struct Hourly: Decodable {
        let time: [String]
        let temperature_2m: [Double]
        let weather_code: [Int]
    }

    let current: Current
    let hourly: Hourly
    let timezone: String
}

