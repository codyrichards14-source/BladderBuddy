import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var sessionStore: SessionStore
    @State private var selectedSession: CathSession?

    private var groupedSessions: [(key: String, value: [CathSession])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: sessionStore.sessions) { session in
            calendar.startOfDay(for: session.date)
        }
        return grouped
            .sorted { $0.key > $1.key }
            .map { (key: $0.key.formatted(.dateTime.year().month(.wide).day()), value: $0.value) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if sessionStore.sessions.isEmpty {
                    ContentUnavailableView(
                        "No Sessions Yet",
                        systemImage: "list.bullet.clipboard",
                        description: Text("Tap \"Log Catheterization\" on the Home tab to record your first session.")
                    )
                } else {
                    List {
                        ForEach(groupedSessions, id: \.key) { group in
                            Section(group.key) {
                                ForEach(group.value) { session in
                                    SessionRow(session: session)
                                        .contentShape(Rectangle())
                                        .onTapGesture { selectedSession = session }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                sessionStore.deleteSession(id: session.id)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .sheet(item: $selectedSession) { session in
                SessionDetailView(session: session)
            }
        }
    }
}

struct SessionRow: View {
    let session: CathSession

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(session.date.formatted(.dateTime.hour().minute()))
                    .font(.headline)
                if !session.notes.isEmpty {
                    Text(session.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if let vol = session.volumeMl {
                VStack(alignment: .trailing, spacing: 1) {
                    Text("\(vol)")
                        .font(.title3.bold())
                        .foregroundStyle(.teal)
                        .monospacedDigit()
                    Text("mL")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("—")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

struct SessionDetailView: View {
    let session: CathSession
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Date & Time") {
                    Text(session.date.formatted(date: .long, time: .shortened))
                }

                Section("Output Volume") {
                    HStack {
                        if let vol = session.volumeMl {
                            Text("\(vol) mL")
                                .font(.title2.bold())
                                .foregroundStyle(.teal)
                        } else {
                            Text("Not recorded")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if !session.notes.isEmpty {
                    Section("Notes") {
                        Text(session.notes)
                    }
                }
            }
            .navigationTitle("Session Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
