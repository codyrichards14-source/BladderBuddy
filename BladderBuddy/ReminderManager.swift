import Foundation
import UserNotifications

class ReminderManager: ObservableObject {
    static let shared = ReminderManager()

    @Published var nextReminderDate: Date?
    @Published var isAuthorized: Bool = false

    private let center = UNUserNotificationCenter.current()
    private let baseID = "bladder_reminder"
    private let settingsKey = "reminderSettings"
    private let nextDateKey = "nextReminderDate"

    init() {
        loadNextReminderDate()
        checkAuthorization()
    }

    // MARK: - Authorization

    func requestAuthorization() async {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
        } catch {
            print("Notification authorization error: \(error)")
        }
    }

    func checkAuthorization() {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized ||
                    settings.authorizationStatus == .provisional
            }
        }
    }

    // MARK: - Scheduling

    func scheduleReminder(settings: ReminderSettings) {
        cancelAll()
        guard settings.isEnabled else { return }

        let intervalHours = Double.random(in: settings.minIntervalHours...settings.maxIntervalHours)
        let intervalSeconds = intervalHours * 3600
        let fireDate = Date().addingTimeInterval(intervalSeconds)

        nextReminderDate = fireDate
        UserDefaults.standard.set(fireDate, forKey: nextDateKey)

        let alertCount = settings.notificationType == .alarm ? 3 : 1

        for i in 0..<alertCount {
            let content = UNMutableNotificationContent()
            content.title = i == 0 ? "Time to Cath" : "Reminder: Time to Cath"
            content.body = i == 0
                ? "It's time to perform bladder catheterization."
                : "Don't forget — bladder catheterization is still needed."
            content.sound = .default
            content.badge = 1

            let delay = intervalSeconds + Double(i * 300)
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
            let request = UNNotificationRequest(
                identifier: "\(baseID)_\(i)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }

    func cancelAll() {
        let ids = (0..<3).map { "\(baseID)_\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
        nextReminderDate = nil
        UserDefaults.standard.removeObject(forKey: nextDateKey)
    }

    // MARK: - Settings persistence

    static func loadSettings() -> ReminderSettings {
        guard let data = UserDefaults.standard.data(forKey: "reminderSettings"),
              let settings = try? JSONDecoder().decode(ReminderSettings.self, from: data)
        else { return ReminderSettings() }
        return settings
    }

    static func saveSettings(_ settings: ReminderSettings) {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: "reminderSettings")
        }
    }

    // MARK: - Private

    private func loadNextReminderDate() {
        if let date = UserDefaults.standard.object(forKey: nextDateKey) as? Date {
            nextReminderDate = date
        }
    }
}
