# AGENTS.md

This repository contains a macOS SwiftUI app built with Xcode.
Use the guidance below when working in this repo.

## Project Layout
- `simpleweather/` contains Swift source files.
- `simpleweather.xcodeproj` is the Xcode project.
- `simpleweatherTests/` contains unit tests.
- `simpleweather.xcodeproj/xcshareddata/xcschemes/simpleweather.xcscheme` defines the shared scheme.
- `simpleweather/simpleweather.entitlements` enables app sandbox + network access.

## Build Commands
- Build (Debug): `xcodebuild build -project simpleweather.xcodeproj -scheme simpleweather -destination 'platform=macOS'`
- Build (Release): `xcodebuild build -project simpleweather.xcodeproj -scheme simpleweather -configuration Release -destination 'platform=macOS'`
- Clean: `xcodebuild clean -project simpleweather.xcodeproj -scheme simpleweather`
- List schemes: `xcodebuild -list -project simpleweather.xcodeproj`

## Test Commands
- Run all unit tests: `xcodebuild test -project simpleweather.xcodeproj -scheme simpleweather -destination 'platform=macOS'`
- Run a single test class: `xcodebuild test -project simpleweather.xcodeproj -scheme simpleweather -destination 'platform=macOS' -only-testing:simpleweatherTests/WeatherServiceTests`
- Run a single test method: `xcodebuild test -project simpleweather.xcodeproj -scheme simpleweather -destination 'platform=macOS' -only-testing:simpleweatherTests/WeatherServiceTests/testSearchCitiesDecodesResults`

## Lint / Format
- No dedicated linter or formatter is configured.
- Keep formatting aligned with existing Swift files.
- Avoid introducing new tools unless requested.

## Swift Code Style
### Imports
- Place `import` statements at the top of the file.
- Keep imports minimal (only what is used).
- Standard order: Foundation first, then SwiftUI, then Combine.

### Formatting
- Use 4-space indentation.
- Place opening braces on the same line as declarations.
- Use trailing commas in multiline arrays and dictionaries.
- Use blank lines to separate logical sections.
- Keep lines reasonably short; wrap long argument lists.

### Naming
- Types: `UpperCamelCase` (e.g., `WeatherService`).
- Functions/variables: `lowerCamelCase` (e.g., `searchCities`).
- Bool variables: use `is/has/should` prefixes (e.g., `isLoading`).
- Avoid one-letter names unless they are obvious loop indices.

### Types and Models
- Prefer `struct` for value types and models.
- Conform to `Codable` for API payloads.
- Use `enum` for fixed sets (e.g., `TemperatureUnit`).
- Keep computed properties pure (no side effects).
- Add `Identifiable` to models used in `ForEach`.
- Keep API models in `WeatherModels.swift`.

### Error Handling
- Use `throws` for recoverable failures.
- Surface user-facing errors via `WeatherStore.errorMessage`.
- Avoid swallowing errors without logging or user feedback.
- Prefer `URLError` for URL construction failures.

### Concurrency
- Use `async/await` for networking.
- Keep UI state updates on the main actor (see `@MainActor`).
- Cancel in-flight tasks when starting a new search.
- Avoid blocking the main thread with long work.

### API / Networking
- Use `URLComponents` for query building.
- Decode JSON with `JSONDecoder` and `Codable` structs.
- Keep endpoints and query keys centralized per method.
- Use injectable `URLSessionDataFetching` in tests.
- Keep API-specific models in `WeatherModels.swift`.
- Keep time zone parsing aligned with `ForecastResponse.timezone`.

### SwiftUI
- Keep view layout in small computed properties.
- Avoid side effects in view bodies.
- Use `@ObservedObject` for shared state.
- Use `@FocusState` for search focus control.
- Keep view modifiers ordered for readability.
- Keep background gradients and accent colors consistent with day/night theme.
- Prefer flexible layouts that scale with window size.

### Testing
- Use `XCTest` with `@testable import simpleweather`.
- Name tests clearly: `test<Behavior>`.
- Keep test data inline and readable.
- Mock networking via `URLSessionDataFetching`.
- Prefer deterministic tests; avoid time-based flakiness.

## Repository Rules
- No Cursor rules found in `.cursor/rules/` or `.cursorrules`.
- No Copilot instructions found in `.github/copilot-instructions.md`.

## Change Discipline
- Keep changes minimal and focused.
- Do not add new dependencies without approval.
- Avoid changing unrelated files.
- Use `edit` for modifications; prefer small patches.
- Do not commit changes unless asked.

## Suggested Workflows
### Update City Search
- Verify networking entitlement remains enabled.
- Update `WeatherService.searchCities` or `WeatherStore` logic.
- Run `xcodebuild test` after changes.

### Add Tests
- Place new tests in `simpleweatherTests/`.
- Ensure the shared scheme includes the test target.
- Use `-only-testing` for fast feedback.

### UI Changes
- Keep background gradients and accent colors consistent.
- Use rounded materials and soft borders for cards.
- Validate contrast for day/night themes.
- Prefer flexible layouts that scale with window size.

### Menu Bar
- Menu bar popover uses `MenuBarPopoverView`.
- Keep popover compact and consistent with app theme.
- Reuse icon mappings from `WeatherService.iconName`.

### Forecast Updates
- Hourly forecasts use `hourly.temperature_2m` + `hourly.weather_code`.
- Limit hourly UI to the next 12 hours.
- Use `ForecastResponse.timezone` for local time formatting.
- Keep periodic refresh logic in `WeatherStore`.

## Troubleshooting
- If networking fails at runtime, re-check entitlements.
- If tests do not run, confirm scheme includes `simpleweatherTests`.
- If build fails after adding files, ensure they are under the correct groups.
- If timezones look wrong, verify `ForecastResponse.timezone` parsing.

## File Locations
- App sources: `simpleweather/*.swift`.
- App entry: `simpleweather/simpleweatherApp.swift`.
- Models: `simpleweather/WeatherModels.swift`.
- Services: `simpleweather/WeatherService.swift`.
- Store: `simpleweather/WeatherStore.swift`.
- View: `simpleweather/ContentView.swift`.
- Tests: `simpleweatherTests/*.swift`.

## Notes for Agents
- Avoid inline comments unless explicitly requested.
- Keep documentation edits within this file unless requested.
- Use `xcodebuild` commands for validation.
- Prefer small, reviewable diffs over broad refactors.
