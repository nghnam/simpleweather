import Foundation

protocol URLSessionDataFetching {
    func data(from url: URL) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionDataFetching {}

struct WeatherService {
    static func searchCities(
        query: String,
        limit: Int,
        session: URLSessionDataFetching = URLSession.shared
    ) async throws -> [GeoCity] {
        var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        components?.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: "\(limit)"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]
        guard let url = components?.url else { throw URLError(.badURL) }
        let (data, _) = try await session.data(from: url)
        let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        return response.results ?? []
    }

    static func fetchWeather(
        for city: GeoCity,
        unit: TemperatureUnit,
        session: URLSessionDataFetching = URLSession.shared
    ) async throws -> WeatherSnapshot {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        var queryItems = [
            URLQueryItem(name: "latitude", value: "\(city.lat)"),
            URLQueryItem(name: "longitude", value: "\(city.lon)"),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code,is_day"),
            URLQueryItem(name: "hourly", value: "temperature_2m,weather_code"),
            URLQueryItem(name: "forecast_hours", value: "12"),
            URLQueryItem(name: "timezone", value: "auto")
        ]
        if unit == .fahrenheit {
            queryItems.append(URLQueryItem(name: "temperature_unit", value: "fahrenheit"))
        }
        components?.queryItems = queryItems
        guard let url = components?.url else { throw URLError(.badURL) }
        let (data, _) = try await session.data(from: url)
        let response = try JSONDecoder().decode(ForecastResponse.self, from: data)
        let isDay = (response.current.is_day ?? 1) == 1
        let summary = summary(for: response.current.weather_code)
        let iconName = iconName(for: response.current.weather_code, isDay: isDay)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: response.timezone) ?? .current
        var hourly: [HourlyForecast] = []
        for (index, time) in response.hourly.time.enumerated() {
            guard index < response.hourly.temperature_2m.count,
                  index < response.hourly.weather_code.count else { continue }
            guard let date = formatter.date(from: time) else { continue }
            let temperature = response.hourly.temperature_2m[index]
            let weatherCode = response.hourly.weather_code[index]
            hourly.append(HourlyForecast(time: date, temperature: temperature, weatherCode: weatherCode))
        }
        if hourly.isEmpty {
            let fallbackFormatter = ISO8601DateFormatter()
            fallbackFormatter.formatOptions = [.withInternetDateTime]
            for (index, time) in response.hourly.time.enumerated() {
                guard index < response.hourly.temperature_2m.count,
                      index < response.hourly.weather_code.count else { continue }
                guard let date = fallbackFormatter.date(from: time) else { continue }
                let temperature = response.hourly.temperature_2m[index]
                let weatherCode = response.hourly.weather_code[index]
                hourly.append(HourlyForecast(time: date, temperature: temperature, weatherCode: weatherCode))
            }
        }
        return WeatherSnapshot(
            location: city.displayName,
            temperature: response.current.temperature_2m,
            summary: summary,
            iconCode: iconName,
            updatedAt: Date(),
            unit: unit,
            hourly: hourly,
            timeZoneIdentifier: response.timezone,
            isDay: isDay
        )
    }

    private static func summary(for code: Int) -> String {
        switch code {
        case 0: return "Clear"
        case 1: return "Mainly clear"
        case 2: return "Partly cloudy"
        case 3: return "Overcast"
        case 45, 48: return "Fog"
        case 51, 53, 55: return "Drizzle"
        case 56, 57: return "Freezing drizzle"
        case 61, 63: return "Rain"
        case 65: return "Heavy rain"
        case 66, 67: return "Freezing rain"
        case 71, 73, 75: return "Snow"
        case 77: return "Snow grains"
        case 80, 81, 82: return "Rain showers"
        case 85, 86: return "Snow showers"
        case 95: return "Thunderstorm"
        case 96, 99: return "Thunderstorm with hail"
        default: return "Unknown"
        }
    }

    static func iconName(for code: Int, isDay: Bool) -> String {
        switch code {
        case 0:
            return isDay ? "sun.max" : "moon.stars"
        case 1:
            return isDay ? "cloud.sun" : "cloud.moon"
        case 2, 3:
            return "cloud"
        case 45, 48:
            return "cloud.fog"
        case 51, 53, 55, 56, 57:
            return "cloud.drizzle"
        case 61, 63:
            return "cloud.rain"
        case 65, 80, 81, 82:
            return "cloud.heavyrain"
        case 66, 67:
            return "cloud.rain"
        case 71, 73, 75:
            return "cloud.snow"
        case 77:
            return "snow"
        case 85, 86:
            return "cloud.snow"
        case 95:
            return "cloud.bolt"
        case 96, 99:
            return "cloud.bolt.rain"
        default:
            return "cloud"
        }
    }
}
