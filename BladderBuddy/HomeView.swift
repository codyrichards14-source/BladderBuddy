import SwiftUI

struct HomeView: View {
    @EnvironmentObject var reminderManager: ReminderManager
    @EnvironmentObject var sessionStore: SessionStore
    @State private var showingLogSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    reminderCard
                    logButton
                    todaySummaryCard
                }
                .padding()
            }
            .navigationTitle("BladderBuddy")
            .sheet(isPresented: $showingLogSheet) {
                LogSessionView()
            }
        }
    }

    // MARK: - Reminder Card

    private var reminderCard: some View {
        VStack(spacing: 16) {
            if let nextDate = reminderManager.nextReminderDate {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let isPast = nextDate <= context.date
                    if isPast {
                        overdueContent
                    } else {
                        countdownContent(targetDate: nextDate, now: context.date)
                    }
                }
            } else {
                noReminderContent
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var overdueContent: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
            Text("Time to Cath!")
                .font(.title.bold())
                .foregroundStyle(.orange)
            Text("Tap the button below to log your session.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private func countdownContent(targetDate: Date, now: Date) -> some View {
        let remaining = max(0, targetDate.timeIntervalSince(now))
        let hours = Int(remaining) / 3600
        let minutes = (Int(remaining) % 3600) / 60
        let seconds = Int(remaining) % 60

        return VStack(spacing: 8) {
            Text("Next Reminder")
                .font(.headline)
                .foregroundStyle(.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                if hours > 0 {
                    CountdownUnit(value: hours, label: "h")
                }
                CountdownUnit(value: minutes, label: "m")
                CountdownUnit(value: seconds, label: "s")
            }
            .font(.system(.largeTitle, design: .monospaced, weight: .bold))
            .foregroundStyle(.teal)

            Text(targetDate.formatted(.dateTime.hour().minute()))
                .font(.caption)
                .foregroundStyle(.secondary)

            Button("Cancel Reminder", role: .destructive) {
                reminderManager.cancelAll()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    private var noReminderContent: some View {
        VStack(spacing: 10) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No Reminder Scheduled")
                .font(.headline)
            Text("Enable reminders in the Schedule tab.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Log Button

    private var logButton: some View {
        Button {
            showingLogSheet = true
        } label: {
            Label("Log Catheterization", systemImage: "plus.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
        }
        .buttonStyle(.borderedProminent)
        .tint(.teal)
        .controlSize(.large)
    }

    // MARK: - Today Summary

    private var todaySummaryCard: some View {
        let today = sessionStore.todaySessions

        return VStack(alignment: .leading, spacing: 14) {
            Text("Today")
                .font(.headline)

            if today.isEmpty {
                Text("No sessions logged today.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 0) {
                    SummaryItem(
                        icon: "number.circle.fill",
                        value: "\(today.count)",
                        label: today.count == 1 ? "Session" : "Sessions"
                    )
                    Divider().frame(height: 44)
                    SummaryItem(
                        icon: "drop.fill",
                        value: totalOutput(for: today),
                        label: "Total Output"
                    )
                    Divider().frame(height: 44)
                    SummaryItem(
                        icon: "clock.fill",
                        value: lastSessionAge(for: today),
                        label: "Last Session"
                    )
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func totalOutput(for sessions: [CathSession]) -> String {
        let total = sessions.compactMap { $0.volumeMl }.reduce(0, +)
        return total > 0 ? "\(total) mL" : "—"
    }

    private func lastSessionAge(for sessions: [CathSession]) -> String {
        guard let last = sessions.first else { return "—" }
        return last.date.formatted(.relative(presentation: .named, unitsStyle: .abbreviated))
    }
}

// MARK: - Supporting Views

struct CountdownUnit: View {
    let value: Int
    let label: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 1) {
            Text(String(format: "%02d", value))
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct SummaryItem: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(.teal)
            Text(value)
                .font(.headline)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
