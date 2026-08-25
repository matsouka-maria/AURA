import Foundation
import UserNotifications

enum NotificationManager {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    static func scheduleDailyGoalReminder(hour: Int = 19, minute: Int = 0) {
        let content = UNMutableNotificationContent()
        content.title = "Study time, boss ✨"
        content.body = "You haven't hit your daily study goal yet — small session now?"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyGoalReminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
