import Foundation
import UserNotifications

@MainActor
final class NotificationService {
    private let center = UNUserNotificationCenter.current()
    private let lastAlertKey = "lastNotifiedHealthAlertID"

    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .badge, .sound])) ?? false
    }

    func notifyIfNew(_ alert: HealthAlert, locationName: String) async {
        guard UserDefaults.standard.string(forKey: lastAlertKey) != alert.id else { return }

        let content = UNMutableNotificationContent()
        content.title = "Public-health notice matched"
        content.body = "\(alert.title) may relate to \(locationName). Review the official notice."
        content.sound = .default

        let request = UNNotificationRequest(identifier: alert.id, content: content, trigger: nil)
        try? await center.add(request)
        UserDefaults.standard.set(alert.id, forKey: lastAlertKey)
    }
}
