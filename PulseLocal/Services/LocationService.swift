import CoreLocation
import Foundation

enum LocationServiceError: LocalizedError {
    case denied
    case restricted
    case unavailable
    case requestInProgress

    var errorDescription: String? {
        switch self {
        case .denied:
            "Location access is off. Enable it in Settings to see notices and hospitals near you."
        case .restricted:
            "Location access is restricted on this device."
        case .unavailable:
            "Your location could not be determined. Please try again."
        case .requestInProgress:
            "A location request is already in progress."
        }
    }
}

@MainActor
final class LocationService: NSObject, @preconcurrency CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<LocationSnapshot, Error>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestCurrentLocation() async throws -> LocationSnapshot {
        guard continuation == nil else { throw LocationServiceError.requestInProgress }

        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            switch manager.authorizationStatus {
            case .notDetermined:
                manager.requestWhenInUseAuthorization()
            case .authorizedAlways, .authorizedWhenInUse:
                manager.requestLocation()
            case .denied:
                finish(.failure(LocationServiceError.denied))
            case .restricted:
                finish(.failure(LocationServiceError.restricted))
            @unknown default:
                finish(.failure(LocationServiceError.unavailable))
            }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard continuation != nil else { return }
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        case .denied:
            finish(.failure(LocationServiceError.denied))
        case .restricted:
            finish(.failure(LocationServiceError.restricted))
        case .notDetermined:
            break
        @unknown default:
            finish(.failure(LocationServiceError.unavailable))
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last(where: { $0.horizontalAccuracy >= 0 }) else {
            finish(.failure(LocationServiceError.unavailable))
            return
        }

        Task {
            let snapshot = await reverseGeocode(location)
            finish(.success(snapshot))
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        finish(.failure(error))
    }

    private func reverseGeocode(_ location: CLLocation) async -> LocationSnapshot {
        let placemark = try? await CLGeocoder().reverseGeocodeLocation(location).first
        return LocationSnapshot(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            locality: placemark?.locality,
            administrativeArea: placemark?.administrativeArea,
            country: placemark?.country,
            countryCode: placemark?.isoCountryCode
        )
    }

    private func finish(_ result: Result<LocationSnapshot, Error>) {
        guard let continuation else { return }
        self.continuation = nil
        continuation.resume(with: result)
    }
}
