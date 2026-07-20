import Foundation
import UserNotifications

/// Schedules a single local reminder for "tonight" whenever a tooth is logged, so
/// the parent doesn't forget the tooth-fairy visit before the kid wakes up. Fully
/// on-device — no push, no network.
enum NotificationService {
    /// The hour (24h, local time) the reminder fires at, unless that hour has
    /// already passed today, in which case it fires a bit later so it's never
    /// scheduled in the past.
    static let defaultReminderHour = 20

    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    /// Schedules (or replaces) tonight's reminder for a given kid + tooth. `now`
    /// and `reminderHour` are injectable for deterministic testing of the fire
    /// date; the actual `UNUserNotificationCenter` call is a thin side effect at
    /// the bottom, kept separate from the pure date math in `fireDate`.
    static func scheduleTonightReminder(kidName: String, toothLabel: String, id: String,
                                          now: Date = Date(), reminderHour: Int = defaultReminderHour) {
        let date = fireDate(now: now, reminderHour: reminderHour)

        let content = UNMutableNotificationContent()
        content.title = "Tooth Fairy tonight"
        content.body = "Don't forget \(kidName)'s \(toothLabel.lowercased()) under the pillow tonight."
        content.sound = .default

        var comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        comps.second = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func cancel(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    /// Pure date math: reminder fires today at `reminderHour` if that time hasn't
    /// passed yet, otherwise one hour from `now` so it still lands the same
    /// evening rather than silently never firing.
    static func fireDate(now: Date, reminderHour: Int) -> Date {
        let calendar = Calendar.current
        var comps = calendar.dateComponents([.year, .month, .day], from: now)
        comps.hour = reminderHour
        comps.minute = 0
        let candidate = calendar.date(from: comps) ?? now
        return candidate > now ? candidate : now.addingTimeInterval(3600)
    }
}
