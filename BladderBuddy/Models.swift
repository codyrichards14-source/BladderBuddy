import Foundation

enum NotificationType: String, Codable, CaseIterable, Identifiable {
    case notification = "Notification"
    case alarm = "Alarm"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .notification: return "bell.fill"
        case .alarm: return "alarm.fill"
        }
    }

    var detail: String {
        switch self {
        case .notification: return "Single alert at the scheduled time"
        case .alarm: return "Three alerts, 5 minutes apart, starting at the scheduled time"
        }
    }
}

struct ReminderSettings: Codable {
    var isEnabled: Bool = false
    var minIntervalHours: Double = 3.0
    var maxIntervalHours: Double = 5.0
    var notificationType: NotificationType = .notification
}

struct CathSession: Codable, Identifiable {
    var id: UUID = UUID()
    var date: Date = Date()
    var volumeMl: Int? = nil
    var notes: String = ""

    var formattedVolume: String {
        volumeMl.map { "\($0) mL" } ?? "Not recorded"
    }
}
