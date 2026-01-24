import XCTest
@testable import simpleweather

final class GeoCityTests: XCTestCase {
    func testDisplayNameOmitsEmptyState() {
        let city = GeoCity(
            name: "London",
            lat: 51.5,
            lon: -0.1,
            country: "United Kingdom",
            state: "",
            countryCode: "GB"
        )

        XCTAssertEqual(city.displayName, "London, United Kingdom")
    }
}
