import XCTest
@testable import simpleweather

final class WeatherServiceTests: XCTestCase {
    func testSearchCitiesDecodesResults() async throws {
        let payload = """
        {
          "results": [
            {
              "name": "London",
              "latitude": 51.50853,
              "longitude": -0.12574,
              "country": "United Kingdom",
              "admin1": "England",
              "country_code": "GB"
            }
          ]
        }
        """
        let data = Data(payload.utf8)
        let url = URL(string: "https://example.com/search")!
        let response = HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        let session = MockURLSession(result: .success((data, response)))

        let cities = try await WeatherService.searchCities(
            query: "London",
            limit: 8,
            session: session
        )

        XCTAssertEqual(cities.count, 1)
        XCTAssertEqual(cities.first?.displayName, "London, England, United Kingdom")
        XCTAssertEqual(cities.first?.countryCode, "GB")
    }
}

private struct MockURLSession: URLSessionDataFetching {
    let result: Result<(Data, URLResponse), Error>

    func data(from url: URL) async throws -> (Data, URLResponse) {
        try result.get()
    }
}
