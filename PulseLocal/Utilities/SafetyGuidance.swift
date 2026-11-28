import Foundation

struct GuidanceItem: Identifiable, Hashable, Sendable {
    let id: String
    let text: String

    init(_ text: String) {
        self.id = text
        self.text = text
    }
}

struct SafetyGuidance: Hashable, Sendable {
    let dos: [GuidanceItem]
    let donts: [GuidanceItem]

    static func forCategory(_ category: PrecautionCategory) -> Self {
        let sharedDos = [
            GuidanceItem("Check the linked public-health notice for updates."),
            GuidanceItem("Contact a qualified clinician if you develop concerning symptoms.")
        ]
        let sharedDonts = [
            GuidanceItem("Do not take antibiotics or prescription medicine without clinical advice."),
            GuidanceItem("Do not share an outbreak claim unless it comes from a trusted health authority.")
        ]

        switch category {
        case .respiratory:
            return Self(
                dos: [
                    GuidanceItem("Improve ventilation in shared indoor spaces."),
                    GuidanceItem("Stay home when sick and follow local masking or testing advice."),
                    GuidanceItem("Wash or sanitize hands after coughing, sneezing, or shared contact.")
                ] + sharedDos,
                donts: [
                    GuidanceItem("Do not attend crowded gatherings while feverish or acutely unwell."),
                    GuidanceItem("Do not assume every cough has the same cause; testing advice varies.")
                ] + sharedDonts
            )
        case .foodAndWater:
            return Self(
                dos: [
                    GuidanceItem("Use safe drinking water and cook food thoroughly."),
                    GuidanceItem("Wash hands before preparing food and after using the toilet."),
                    GuidanceItem("Use oral rehydration guidance from a clinician for significant fluid loss.")
                ] + sharedDos,
                donts: [
                    GuidanceItem("Do not consume food or water covered by an official recall or warning."),
                    GuidanceItem("Do not ignore signs of dehydration, especially in children or older adults.")
                ] + sharedDonts
            )
        case .mosquitoAndTick:
            return Self(
                dos: [
                    GuidanceItem("Use an authority-recommended insect repellent and protective clothing."),
                    GuidanceItem("Remove standing water around the home where practical."),
                    GuidanceItem("Check skin and clothing for ticks after time outdoors.")
                ] + sharedDos,
                donts: [
                    GuidanceItem("Do not rely on unproven repellents or remedies."),
                    GuidanceItem("Do not ignore fever or severe symptoms after travel or a known bite.")
                ] + sharedDonts
            )
        case .contact:
            return Self(
                dos: [
                    GuidanceItem("Avoid direct contact with a rash, lesions, or bodily fluids."),
                    GuidanceItem("Clean shared high-touch items and follow isolation advice if issued."),
                    GuidanceItem("Tell a clinician about relevant close contacts or recent travel.")
                ] + sharedDos,
                donts: [
                    GuidanceItem("Do not share bedding, towels, or personal items with someone who is ill."),
                    GuidanceItem("Do not handle potentially contaminated materials without guidance.")
                ] + sharedDonts
            )
        case .general:
            return Self(
                dos: [
                    GuidanceItem("Wash hands regularly and keep routine vaccinations up to date."),
                    GuidanceItem("Follow instructions from local public-health officials."),
                    GuidanceItem("Keep emergency and health-authority contacts available.")
                ] + sharedDos,
                donts: [
                    GuidanceItem("Do not treat an online notice as a personal diagnosis."),
                    GuidanceItem("Do not delay urgent care because of information in this app.")
                ] + sharedDonts
            )
        }
    }
}

enum EmergencyDirectory {
    static func number(for countryCode: String?) -> String? {
        switch countryCode?.uppercased() {
        case "US", "CA": "911"
        case "GB", "BD": "999"
        case "AU": "000"
        case "IN", "DE", "FR", "ES", "IT", "NL", "BE", "SE", "NO", "DK", "FI", "IE", "PT", "PL": "112"
        default: nil
        }
    }
}

enum NationalHealthDirectory {
    static func contact(for countryCode: String?) -> PublicHealthContact? {
        switch countryCode?.uppercased() {
        case "US":
            PublicHealthContact(
                name: "CDC-INFO",
                phone: "+1 800 232 4636",
                website: URL(string: "https://www.cdc.gov/cdc-info/"),
                note: "National public-health information line"
            )
        default:
            nil
        }
    }
}
