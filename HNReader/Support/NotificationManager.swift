import Foundation
import UserNotifications

/// Daily "digest" reminder. The user switches it on or off in Settings;
/// permission is only requested when they switch it on.
enum NotificationManager {
    static let reminderID = "daily-digest-reminder"
    static let testID = "daily-digest-test"

    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        default:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        }
    }

    /// Every day at 9 AM.
    static func scheduleDailyReminder() async {
        var date = DateComponents()
        date.hour = 9
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let request = UNNotificationRequest(identifier: reminderID, content: makeContent(), trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    static func cancelReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminderID])
    }

    /// Fires 5 seconds from now, for demos and screenshots.
    static func sendTestNotification() async {
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: testID, content: makeContent(), trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    private static func makeContent() -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Your daily tech digest 📰")
        content.body = String(localized: "Today's top stories are waiting in HN Reader.")
        content.sound = .default
        return content
    }
}
