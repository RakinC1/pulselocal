import CoreLocation
import Foundation
import MapKit

struct PlacesService {
    func hospitals(near location: LocationSnapshot) async throws -> [NearbyPlace] {
        let request = MKLocalPointsOfInterestRequest(center: location.coordinate, radius: 25_000)
        request.pointOfInterestFilter = MKPointOfInterestFilter(including: [.hospital])
        let response = try await perform(request: request)
        return response.mapItems
            .compactMap { place(from: $0, origin: location.coordinate) }
            .sorted { $0.distanceMeters < $1.distanceMeters }
            .prefix(12)
            .map { $0 }
    }

    func healthAuthority(near location: LocationSnapshot) async throws -> PublicHealthContact? {
        let region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: 60_000,
            longitudinalMeters: 60_000
        )
        let request = MKLocalSearch.Request(naturalLanguageQuery: "public health department", region: region)
        request.resultTypes = .pointOfInterest
        let response = try await perform(request: request)

        guard let item = response.mapItems.first(where: { $0.phoneNumber != nil }) ?? response.mapItems.first else {
            return nil
        }
        return PublicHealthContact(
            name: item.name ?? "Nearby public-health office",
            phone: item.phoneNumber,
            website: item.url,
            note: item.placemark.title ?? "Located using Apple Maps"
        )
    }

    private func perform(request: MKLocalSearch.Request) async throws -> MKLocalSearch.Response {
        try await withCheckedThrowingContinuation { continuation in
            MKLocalSearch(request: request).start { response, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let response {
                    continuation.resume(returning: response)
                } else {
                    continuation.resume(throwing: OutbreakServiceError.invalidResponse)
                }
            }
        }
    }

    private func perform(request: MKLocalPointsOfInterestRequest) async throws -> MKLocalSearch.Response {
        try await withCheckedThrowingContinuation { continuation in
            MKLocalSearch(request: request).start { response, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let response {
                    continuation.resume(returning: response)
                } else {
                    continuation.resume(throwing: OutbreakServiceError.invalidResponse)
                }
            }
        }
    }

    private func place(from item: MKMapItem, origin: CLLocationCoordinate2D) -> NearbyPlace? {
        guard let name = item.name else { return nil }
        let coordinate = item.placemark.coordinate
        let originLocation = CLLocation(latitude: origin.latitude, longitude: origin.longitude)
        let destination = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return NearbyPlace(
            id: "\(name)-\(coordinate.latitude)-\(coordinate.longitude)",
            name: name,
            address: item.placemark.title ?? "Address unavailable",
            phone: item.phoneNumber,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            distanceMeters: originLocation.distance(from: destination)
        )
    }
}
