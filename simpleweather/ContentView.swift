//
//  ContentView.swift
//  simpleweather
//
//  Created by Nguyen Hoang Nam on 10/1/26.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var store: WeatherStore
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        ZStack {
            backgroundGradient
            VStack(alignment: .leading, spacing: 14) {
                header
                searchField
                if !store.searchResults.isEmpty {
                    searchResults
                }
                statusSection
            if let weather = store.weather {
                weatherDisplay(weather)
                if !store.nextHourlyForecasts.isEmpty {
                    hourlyForecastRow(
                        store.nextHourlyForecasts,
                        unit: store.unit,
                        timeZoneIdentifier: weather.timeZoneIdentifier
                    )
                }
            } else {
                emptyState
            }
            controls
        }

            .padding(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            Task { await store.refreshIfNeeded() }
        }
        .onChange(of: store.query) { _, newValue in
            store.search(for: newValue)
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: backgroundColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            RadialGradient(
                colors: [accentColor.opacity(0.25), Color.clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 320
            )
        )
    }

    private var accentGradient: LinearGradient {
        LinearGradient(colors: [accentColor, accentSecondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var isDayTheme: Bool {
        store.weather?.isDay ?? true
    }

    private var backgroundColors: [Color] {
        if isDayTheme {
            return [
                Color(red: 0.1, green: 0.2, blue: 0.34),
                Color(red: 0.12, green: 0.24, blue: 0.4),
                Color(red: 0.1, green: 0.18, blue: 0.3)
            ]
        }
        return [
            Color(red: 0.04, green: 0.05, blue: 0.12),
            Color(red: 0.06, green: 0.08, blue: 0.16),
            Color(red: 0.08, green: 0.08, blue: 0.18)
        ]
    }

    private var accentColor: Color {
        isDayTheme ? Color.cyan : Color.indigo
    }

    private var accentSecondaryColor: Color {
        isDayTheme ? Color.blue : Color.purple
    }

    private var cardGradient: LinearGradient {
        LinearGradient(
            colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func hourFormatter(for timeZoneIdentifier: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "ha"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: timeZoneIdentifier) ?? .current
        return formatter
    }

    private func formattedLocalTime(for weather: WeatherSnapshot) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: weather.timeZoneIdentifier) ?? .current
        return formatter.string(from: Date())
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: isDayTheme ? "sun.max.fill" : "moon.stars.fill")
                .font(.title3)
                .foregroundStyle(accentGradient)
                .shadow(color: accentColor.opacity(0.35), radius: 6, x: 0, y: 2)
            Text("Simple Weather")
                .font(.title3.weight(.semibold))
                .foregroundStyle(accentGradient)
        }
    }

    private var searchField: some View {
        TextField("Search city", text: $store.query)
            .textFieldStyle(.plain)
            .padding(10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .focused($isSearchFocused)
            .onSubmit {
                store.selectFirstResult()
            }
    }

    private var searchResults: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(store.searchResults) { result in
                    Button {
                        store.select(result)
                        isSearchFocused = false
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(result.displayName)
                                .font(.subheadline)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            if let state = result.state, !state.isEmpty {
                                Text(state)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 2)
    }

                    .buttonStyle(.plain)
                    .padding(10)
                    .background(cardGradient, in: RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
                }
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, minHeight: searchResultsHeight, maxHeight: searchResultsHeight, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
        .padding(.top, 4)
        .padding(.bottom, 6)
    }

    private var searchResultsHeight: CGFloat {
        let rowHeight: CGFloat = 54
        let basePadding: CGFloat = 16
        let height = (CGFloat(store.searchResults.count) * rowHeight) + basePadding
        return min(height, 180)
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            if store.isLoading {
                HStack(spacing: 6) {
                    ProgressView()
                        .scaleEffect(0.7)
                    Text("Updating weather...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            if let message = store.errorMessage {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private func weatherDisplay(_ weather: WeatherSnapshot) -> some View {
        let accent = weatherAccent(for: weather)
        return HStack(alignment: .center, spacing: 14) {
            WeatherIconView(iconCode: accent.iconName, tint: accent.tint)
            VStack(alignment: .leading, spacing: 6) {
                Text(weather.temperatureText)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                Text("Local time \(formattedLocalTime(for: weather))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
                Text(weather.location)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                Text(weather.summary)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(cardGradient, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 6)
    }

    private func hourlyForecastRow(
        _ forecasts: [HourlyForecast],
        unit: TemperatureUnit,
        timeZoneIdentifier: String
    ) -> some View {
        let formatter = hourFormatter(for: timeZoneIdentifier)
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(forecasts) { forecast in
                    VStack(spacing: 4) {
                        Text(formatter.string(from: forecast.time))
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                        WeatherIconView(
                            iconCode: hourlyIconName(for: forecast),
                            tint: accentColor.opacity(0.9),
                            size: 18
                        )
                        Text("\(Int(forecast.temperature.rounded()))\(unit.symbol)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    .padding(8)
                    .background(cardGradient, in: RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                }
            }
        }
    }

    private struct WeatherAccent {
        let iconName: String
        let tint: Color
    }

    private func hourlyIconName(for forecast: HourlyForecast) -> String {
        let hour = Calendar.current.component(.hour, from: forecast.time)
        let isDay = hour >= 6 && hour < 18
        return WeatherService.iconName(for: forecast.weatherCode, isDay: isDay)
    }

    private func weatherAccent(for weather: WeatherSnapshot) -> WeatherAccent {
        let summary = weather.summary.lowercased()
        let temperatureCelsius = weather.unit == .celsius
            ? weather.temperature
            : (weather.temperature - 32) * 5 / 9
        if temperatureCelsius <= 5 || summary.contains("snow") || summary.contains("freezing") {
            return WeatherAccent(iconName: "snowflake", tint: Color.cyan)
        }
        if summary.contains("rain") || summary.contains("drizzle") || summary.contains("thunder") {
            return WeatherAccent(iconName: "cloud.rain.fill", tint: Color.blue)
        }
        return WeatherAccent(iconName: "sun.max.fill", tint: Color.yellow)
    }

    private var emptyState: some View {
        Text("Search for a city to see its weather.")
            .font(.caption)
            .foregroundStyle(.white.opacity(0.65))
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Picker("Units", selection: $store.unit) {
                ForEach(TemperatureUnit.allCases) { unit in
                    Text(unit.shortLabel).tag(unit)
                }
            }
            .pickerStyle(.segmented)
            .tint(accentColor)

            Button("Refresh") {
                Task { await store.refreshIfNeeded(force: true) }
            }
            .buttonStyle(.borderedProminent)
            .tint(accentColor)

            Button("Quit") {
                NSApp.terminate(nil)
            }
            .buttonStyle(.bordered)
            .tint(.white.opacity(0.7))
        }
        .padding(.top, 2)
    }
}

struct MenuBarPopoverView: View {
    @ObservedObject var store: WeatherStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            statusSection
            Divider()
                .overlay(Color.white.opacity(0.12))
            if let weather = store.weather {
                weatherSummary(weather)
            } else {
                emptyState
            }
            Divider()
                .overlay(Color.white.opacity(0.08))
            controls
        }
        .padding(18)
        .background(backgroundGradient)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
        .frame(width: 320)
        .onAppear {
            Task { await store.refreshIfNeeded() }
        }
    }

    private var header: some View {
        Text("Simple Weather")
            .font(.title3.weight(.semibold))
            .foregroundStyle(accentGradient)
            .shadow(color: accentColor.opacity(0.35), radius: 6, x: 0, y: 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 2)
    }


    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            if store.isLoading {
                HStack(spacing: 6) {
                    ProgressView()
                        .scaleEffect(0.7)
                    Text("Updating weather...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            if let message = store.errorMessage {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private var emptyState: some View {
        Text("Search for a city to see its weather.")
            .font(.caption)
            .foregroundStyle(.white.opacity(0.65))
    }

    private func weatherSummary(_ weather: WeatherSnapshot) -> some View {
        let accent = weatherAccent(for: weather)
        return HStack(alignment: .center, spacing: 14) {
            WeatherIconView(iconCode: accent.iconName, tint: accent.tint, size: 42)
            VStack(alignment: .leading, spacing: 6) {
                Text(weather.temperatureText)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                Text("Local time \(formattedLocalTime(for: weather))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
                Text(weather.location)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                Text(weather.summary)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(cardGradient)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(accent.tint.opacity(0.12), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 6)
    }

    private func formattedLocalTime(for weather: WeatherSnapshot) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: weather.timeZoneIdentifier) ?? .current
        return formatter.string(from: Date())
    }

    private struct WeatherAccent {
        let iconName: String
        let tint: Color
    }

    private func weatherAccent(for weather: WeatherSnapshot) -> WeatherAccent {
        let summary = weather.summary.lowercased()
        let temperatureCelsius = weather.unit == .celsius
            ? weather.temperature
            : (weather.temperature - 32) * 5 / 9
        if temperatureCelsius <= 5 || summary.contains("snow") || summary.contains("freezing") {
            return WeatherAccent(iconName: "snowflake", tint: Color.cyan)
        }
        if summary.contains("rain") || summary.contains("drizzle") || summary.contains("thunder") {
            return WeatherAccent(iconName: "cloud.rain.fill", tint: Color.blue)
        }
        return WeatherAccent(iconName: "sun.max.fill", tint: Color.yellow)
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button("Refresh") {
                Task { await store.refreshIfNeeded(force: true) }
            }
            .buttonStyle(.borderedProminent)
            .tint(accentColor)
            .controlSize(.small)

            Button("Quit") {
                NSApp.terminate(nil)
            }
            .buttonStyle(.bordered)
            .tint(.white.opacity(0.7))
            .controlSize(.small)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 2)
    }

    private var isDayTheme: Bool {
        store.weather?.isDay ?? true
    }

    private var backgroundColors: [Color] {
        if isDayTheme {
            return [
                Color(red: 0.1, green: 0.2, blue: 0.34),
                Color(red: 0.12, green: 0.24, blue: 0.4),
                Color(red: 0.1, green: 0.18, blue: 0.3)
            ]
        }
        return [
            Color(red: 0.04, green: 0.05, blue: 0.12),
            Color(red: 0.06, green: 0.08, blue: 0.16),
            Color(red: 0.08, green: 0.08, blue: 0.18)
        ]
    }

    private var accentColor: Color {
        isDayTheme ? Color.cyan : Color.indigo
    }

    private var accentSecondaryColor: Color {
        isDayTheme ? Color.blue : Color.purple
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: backgroundColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            RadialGradient(
                colors: [accentColor.opacity(0.28), Color.clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 300
            )
        )
    }

    private var accentGradient: LinearGradient {
        LinearGradient(colors: [accentColor, accentSecondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var cardGradient: LinearGradient {
        LinearGradient(
            colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct WeatherIconView: View {
    let iconCode: String
    var tint: Color = .secondary
    var size: CGFloat = 44

    var body: some View {
        Image(systemName: iconCode)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .foregroundStyle(tint)
            .shadow(color: tint.opacity(0.3), radius: 6, x: 0, y: 3)
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(store: WeatherStore())
            .frame(width: 320)
    }
}
#endif

