import Foundation

class SessionStore: ObservableObject {
    static let shared = SessionStore()

    @Published var sessions: [CathSession] = []

    private let storageKey = "cath_sessions"

    var todaySessions: [CathSession] {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        return sessions.filter { $0.date >= startOfDay }
    }

    init() {
        load()
    }

    func add(_ session: CathSession) {
        sessions.insert(session, at: 0)
        save()
    }

    func deleteSession(id: UUID) {
        sessions.removeAll { $0.id == id }
        save()
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([CathSession].self, from: data)
        else { return }
        sessions = decoded
    }
}
