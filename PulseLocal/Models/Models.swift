import CoreLocation
import Foundation

struct HealthAlert: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let advice: String
    let overview: String
    let publishedAt: Date
    let sourceURL: URL

    var category: PrecautionCategory {
        PrecautionCategory.classify("\(title) \(summary) \(overview)")
    }
}

enum PrecautionCategory: String, CaseIterable, Identifiable, Sendable {
    case respiratory = "Respiratory"
    case foodAndWater = "Food & water"
    case mosquitoAndTick = "Mosquito & tick"
    case contact = "Close contact"
    case general = "General"

    var id: String { rawValue }

    static func classify(_ text: String) -> Self {
        let value = text.lowercased()
        if value.containsAny(of: ["influenza", "covid", "coronavirus", "mers", "respiratory", "pneumonia", "measles"]) {
            return .respiratory
        }
        if value.containsAny(of: ["cholera", "food", "waterborne", "salmonella", "e. coli", "diarrhoea", "diarrhea"]) {
            return .foodAndWater
        }
        if value.containsAny(of: ["dengue", "malaria", "zika", "chikungunya", "mosquito", "tick", "yellow fever"]) {
            return .mosquitoAndTick
        }
        if value.containsAny(of: ["mpox", "ebola", "meningococcal", "contact", "rash"]) {
            return .contact
        }
        return .general
    }
}

struct LocationSnapshot: Equatable, Sendable {
    let latitude: Double
    let longitude: Double
    let locality: String?
    let administrativeArea: String?
    let country: String?
    let countryCode: String?

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var displayName: String {
        let parts = [locality, administrativeArea, country]
            .compactMap { $0 }
            .reduce(into: [String]()) { result, value in
                if !result.contains(value) { result.append(value) }
            }
        return parts.isEmpty ? "Current location" : parts.joined(separator: ", ")
    }
}

struct NearbyPlace: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let address: String
    let phone: String?
    let latitude: Double
    let longitude: Double
    let distanceMeters: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var distanceText: String {
        Measurement(value: distanceMeters, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .road))
    }

    var directionsURL: URL? {
        URL(string: "http://maps.apple.com/?daddr=\(latitude),\(longitude)&dirflg=d")
    }

    var phoneURL: URL? {
        phone.flatMap(Telephone.url(for:))
    }
}

struct PublicHealthContact: Hashable, Sendable {
    let name: String
    let phone: String?
    let website: URL?
    let note: String

    var phoneURL: URL? {
        phone.flatMap(Telephone.url(for:))
    }
}

enum Telephone {
    static func url(for phone: String) -> URL? {
        let allowed = phone.filter { $0.isNumber || $0 == "+" }
        return allowed.isEmpty ? nil : URL(string: "tel:\(allowed)")
    }
}

private extension String {
    func containsAny(of terms: [String]) -> Bool {
        terms.contains(where: contains)
    }
}
