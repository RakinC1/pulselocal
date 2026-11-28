import Combine
import Foundation

enum DashboardLoadPhase: Equatable {
    case idle
    case locating
    case loading
    case loaded
}

@MainActor
final class DashboardModel: ObservableObject {
    @Published private(set) var phase: DashboardLoadPhase = .idle
    @Published private(set) var location: LocationSnapshot?
    @Published private(set) var localAlerts: [HealthAlert] = []
    @Published private(set) var globalAlerts: [HealthAlert] = []
    @Published private(set) var hospitals: [NearbyPlace] = []
    @Published private(set) var localHealthAuthority: PublicHealthContact?
    @Published private(set) var lastUpdated: Date?
    @Published private(set) var errorMessage: String?
    @Published private(set) var notificationsEnabled = false

    private let locationService: LocationService
    private let outbreakService: OutbreakService
    private let placesService: PlacesService
    private let notificationService: NotificationService

    init(
        outbreakService: OutbreakService = OutbreakService(),
        placesService: PlacesService = PlacesService()
    ) {
        self.locationService = LocationService()
        self.outbreakService = outbreakService
        self.placesService = placesService
        self.notificationService = NotificationService()
    }

    var nationalHealthContact: PublicHealthContact? {
        NationalHealthDirectory.contact(for: location?.countryCode)
    }

    var emergencyNumber: String? {
        EmergencyDirectory.number(for: location?.countryCode)
    }

    func requestLocationAndRefresh() async {
        phase = .locating
        errorMessage = nil
        do {
            let snapshot = try await locationService.requestCurrentLocation()
            location = snapshot
            await loadData(for: snapshot)
        } catch {
            phase = .idle
            errorMessage = error.localizedDescription
        }
    }

    func refresh() async {
        guard let location else {
            await requestLocationAndRefresh()
            return
        }
        await loadData(for: location)
    }

    func enableNotifications() async {
        notificationsEnabled = await notificationService.requestPermission()
        if notificationsEnabled, let alert = localAlerts.first, let location {
            await notificationService.notifyIfNew(alert, locationName: location.displayName)
        }
    }

    private func loadData(for location: LocationSnapshot) async {
        phase = .loading
        errorMessage = nil

        async let alertsResult = fetchAlertsResult()
        async let hospitalsResult = fetchHospitalsResult(near: location)
        async let authorityResult = fetchAuthorityResult(near: location)
        let (alerts, nearbyHospitals, authority) = await (alertsResult, hospitalsResult, authorityResult)

        switch alerts {
        case .success(let fetchedAlerts):
            globalAlerts = Array(fetchedAlerts.prefix(16))
            localAlerts = fetchedAlerts.filter { LocationAlertMatcher.matches($0, location: location) }
        case .failure(let error):
            errorMessage = "Health notices could not be refreshed: \(error.localizedDescription)"
        }

        if case .success(let fetchedHospitals) = nearbyHospitals {
            hospitals = fetchedHospitals
        }
        if case .success(let fetchedAuthority) = authority {
            localHealthAuthority = fetchedAuthority
        }

        lastUpdated = Date()
        phase = .loaded

        if notificationsEnabled, let alert = localAlerts.first {
            await notificationService.notifyIfNew(alert, locationName: location.displayName)
        }
    }

    private func fetchAlertsResult() async -> Result<[HealthAlert], Error> {
        do { return .success(try await outbreakService.fetchRecentAlerts()) }
        catch { return .failure(error) }
    }

    private func fetchHospitalsResult(near location: LocationSnapshot) async -> Result<[NearbyPlace], Error> {
        do { return .success(try await placesService.hospitals(near: location)) }
        catch { return .failure(error) }
    }

    private func fetchAuthorityResult(near location: LocationSnapshot) async -> Result<PublicHealthContact?, Error> {
        do { return .success(try await placesService.healthAuthority(near: location)) }
        catch { return .failure(error) }
    }
}

extension DashboardModel {
    static func preview() -> DashboardModel {
        let model = DashboardModel()
        let location = LocationSnapshot(
            latitude: 40.7128,
            longitude: -74.0060,
            locality: "New York",
            administrativeArea: "New York",
            country: "United States",
            countryCode: "US"
        )
        let alert = HealthAlert(
            id: "preview-alert",
            title: "Respiratory illness – United States of America",
            summary: "A sample official public-health notice for previewing the interface.",
            advice: "Follow advice from local health authorities and seek care when needed.",
            overview: "This fixture contains no live health information.",
            publishedAt: Date().addingTimeInterval(-86_400 * 3),
            sourceURL: URL(string: "https://www.who.int/emergencies/disease-outbreak-news")!
        )
        model.location = location
        model.localAlerts = [alert]
        model.globalAlerts = [alert]
        model.hospitals = [
            NearbyPlace(
                id: "preview-hospital",
                name: "Harbor Medical Center",
                address: "100 Health Avenue, New York, NY",
                phone: "+1 212 555 0100",
                latitude: 40.718,
                longitude: -74.001,
                distanceMeters: 1_250
            )
        ]
        model.localHealthAuthority = PublicHealthContact(
            name: "City Health Department",
            phone: "+1 212 555 0111",
            website: URL(string: "https://example.com"),
            note: "Preview contact — not a real number"
        )
        model.lastUpdated = Date()
        model.phase = .loaded
        return model
    }
}

enum LocationAlertMatcher {
    static func matches(_ alert: HealthAlert, location: LocationSnapshot) -> Bool {
        let title = normalize(alert.title)
        let summary = normalize(alert.summary)
        let overview = normalize(alert.overview)

        let localityTerms = [location.locality, location.administrativeArea]
            .compactMap { $0 }
            .filter { $0.count >= 4 }
            .map(normalize)
        if localityTerms.contains(where: { title.contains($0) || summary.contains($0) || overview.contains($0) }) {
            return true
        }

        return countryTerms(for: location).contains(where: { term in
            title.contains(term) || summary.contains(term)
        })
    }

    private static func countryTerms(for location: LocationSnapshot) -> [String] {
        var terms = [location.country].compactMap { $0 }.map(normalize)
        switch location.countryCode?.uppercased() {
        case "US": terms += ["united states", "u.s.", "usa"]
        case "GB": terms += ["united kingdom", "england", "scotland", "wales", "northern ireland"]
        case "BD": terms += ["bangladesh"]
        case "IN": terms += ["india"]
        case "CA": terms += ["canada"]
        case "AU": terms += ["australia"]
        default: break
        }
        return terms.filter { $0.count >= 4 }
    }

    private static func normalize(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .lowercased()
    }
}
