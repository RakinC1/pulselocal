import XCTest
@testable import PulseLocal

final class PulseLocalTests: XCTestCase {
    func testLocationMatcherMatchesCountryInTitle() {
        let alert = makeAlert(title: "Example illness – United States of America")
        let location = LocationSnapshot(
            latitude: 40.7,
            longitude: -74,
            locality: "New York",
            administrativeArea: "New York",
            country: "United States",
            countryCode: "US"
        )

        XCTAssertTrue(LocationAlertMatcher.matches(alert, location: location))
    }

    func testLocationMatcherDoesNotTreatWorldwideNoticeAsLocal() {
        let alert = makeAlert(title: "Example illness – global update")
        let location = LocationSnapshot(
            latitude: 40.7,
            longitude: -74,
            locality: "New York",
            administrativeArea: "New York",
            country: "United States",
            countryCode: "US"
        )

        XCTAssertFalse(LocationAlertMatcher.matches(alert, location: location))
    }

    func testRespiratoryGuidanceIncludesVentilation() {
        let guidance = SafetyGuidance.forCategory(.respiratory)
        XCTAssertTrue(guidance.dos.contains(where: { $0.text.localizedCaseInsensitiveContains("ventilation") }))
    }

    func testTelephoneURLRemovesFormatting() {
        XCTAssertEqual(Telephone.url(for: "+1 (800) 232-4636")?.absoluteString, "tel:+18002324636")
    }

    private func makeAlert(title: String) -> HealthAlert {
        HealthAlert(
            id: UUID().uuidString,
            title: title,
            summary: "",
            advice: "",
            overview: "",
            publishedAt: Date(),
            sourceURL: URL(string: "https://www.who.int")!
        )
    }
}
