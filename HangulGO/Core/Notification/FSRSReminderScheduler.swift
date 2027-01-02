import Foundation
import UserNotifications

/// Offline local notification scheduler for daily FSRS-6 review reminders.
enum FSRSReminderScheduler: Sendable {
    static let dailyRequestIdentifier = "hangulgo_fsrs_daily_reminder"
    static let testRequestIdentifier = "hangulgo_fsrs_test_reminder"

    static func nextTriggerDateComponents(hour: Int, minute: Int) -> DateComponents {
        var components = DateComponents()
        components.hour = min(23, max(0, hour))
        components.minute = min(59, max(0, minute))
        return components
    }

    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func scheduleDaily(hour: Int, minute: Int, dueCount: Int, topWord: String?) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [dailyRequestIdentifier])

        let content = UNMutableNotificationContent()
        content.title = dueCount > 0
            ? "한글GO! · \(dueCount) Kartu Siap Diulas"
            : "한글GO! · Waktunya Latihan 5 Menit"
        if let topWord, !topWord.isEmpty, dueCount > 1 {
            content.body = "Mulai dari \"\(topWord)\" dan \(dueCount - 1) kartu lainnya."
        } else if let topWord, !topWord.isEmpty {
            content.body = "Kartu \"\(topWord)\" siap diulas sekarang."
        } else {
            content.body = "Luangkan 5 menit hari ini agar kosakata Korea tetap nempel."
        }
        content.sound = .default
        content.userInfo = ["deepLink": WidgetDeepLink.fsrsReviewURL.absoluteString]

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: nextTriggerDateComponents(hour: hour, minute: minute),
            repeats: true
        )
        let request = UNNotificationRequest(
            identifier: dailyRequestIdentifier,
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    static func cancel() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [dailyRequestIdentifier])
    }

    static func sendTestNotification(dueCount: Int, topWord: String?) {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        let count = max(1, dueCount)
        content.title = "한글GO! · \(count) Kartu Siap Diulas"
        if let topWord, !topWord.isEmpty {
            content.body = "Notifikasi tes aktif — mulai dari \"\(topWord)\"."
        } else {
            content.body = "Notifikasi pengingat FSRS-6 siap digunakan."
        }
        content.sound = .default
        content.userInfo = ["deepLink": WidgetDeepLink.fsrsReviewURL.absoluteString]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(
            identifier: testRequestIdentifier,
            content: content,
            trigger: trigger
        )
        center.add(request)
    }
}
