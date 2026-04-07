import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var reminderManager: ReminderManager
    @Environment(\.openURL) var openURL
    @State private var settings: ReminderSettings = ReminderSettings()

    var body: some View {
        NavigationStack {
            Form {
                // Enable toggle
                Section {
                    Toggle(isOn: $settings.isEnabled) {
                        Label("Enable Reminders", systemImage: "bell.fill")
                    }
                    .onChange(of: settings.isEnabled) {
                        saveAndApply()
                    }
                } footer: {
                    Text("When enabled, you'll be reminded to perform catheterization at intervals you set below.")
                }

                if settings.isEnabled {
                    // Interval section
                    Section {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Minimum")
                                Spacer()
                                Text(formatHours(settings.minIntervalHours))
                                    .foregroundStyle(.teal)
                                    .fontWeight(.semibold)
                                    .monospacedDigit()
                            }
                            Slider(value: $settings.minIntervalHours, in: 1...12, step: 0.5)
                                .tint(.teal)
                                .onChange(of: settings.minIntervalHours) {
                                    if settings.minIntervalHours > settings.maxIntervalHours {
                                        settings.maxIntervalHours = settings.minIntervalHours
                                    }
                                    saveAndApply()
                                }
                        }
                        .padding(.vertical, 4)

                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Maximum")
                                Spacer()
                                Text(formatHours(settings.maxIntervalHours))
                                    .foregroundStyle(.teal)
                                    .fontWeight(.semibold)
                                    .monospacedDigit()
                            }
                            Slider(value: $settings.maxIntervalHours, in: 1...12, step: 0.5)
                                .tint(.teal)
                                .onChange(of: settings.maxIntervalHours) {
                                    if settings.maxIntervalHours < settings.minIntervalHours {
                                        settings.minIntervalHours = settings.maxIntervalHours
                                    }
                                    saveAndApply()
                                }
                        }
                        .padding(.vertical, 4)
                    } header: {
                        Text("Interval")
                    } footer: {
                        Text("Reminders fire at a random time between \(formatHours(settings.minIntervalHours)) and \(formatHours(settings.maxIntervalHours)) after each logged session.")
                    }

                    // Alert type section
                    Section {
                        Picker("Alert Type", selection: $settings.notificationType) {
                            ForEach(NotificationType.allCases) { type in
                                Label(type.rawValue, systemImage: type.icon).tag(type)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: settings.notificationType) {
                            saveAndApply()
                        }

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: settings.notificationType.icon)
                                .foregroundStyle(.teal)
                            Text(settings.notificationType.detail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    } header: {
                        Text("Alert Type")
                    }

                    // Next reminder status
                    if let nextDate = reminderManager.nextReminderDate {
                        Section("Next Reminder") {
                            HStack {
                                Image(systemName: "clock.fill")
                                    .foregroundStyle(.teal)
                                Text(nextDate.formatted(.dateTime.weekday(.wide).hour().minute()))
                            }
                            Button("Reschedule Now") {
                                reminderManager.scheduleReminder(settings: settings)
                            }
                            .foregroundStyle(.teal)
                        }
                    } else {
                        Section {
                            Button {
                                reminderManager.scheduleReminder(settings: settings)
                            } label: {
                                Label("Schedule First Reminder", systemImage: "clock.arrow.circlepath")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.teal)
                        }
                    }
                }

                // Notification permission warning
                if !reminderManager.isAuthorized {
                    Section {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Notifications Disabled")
                                    .fontWeight(.semibold)
                                Text("BladderBuddy needs notification permission to send reminders.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Button("Open Settings") {
                            if let url = URL(string: "app-settings:") {
                                openURL(url)
                            }
                        }
                        .foregroundStyle(.teal)
                    }
                }
            }
            .navigationTitle("Schedule")
        }
        .onAppear {
            settings = ReminderManager.loadSettings()
        }
    }

    private func formatHours(_ hours: Double) -> String {
        if hours == hours.rounded(.toNearestOrAwayFromZero) && hours == Double(Int(hours)) {
            return "\(Int(hours))h"
        }
        return String(format: "%.1fh", hours)
    }

    private func saveAndApply() {
        ReminderManager.saveSettings(settings)
        if settings.isEnabled {
            reminderManager.scheduleReminder(settings: settings)
        } else {
            reminderManager.cancelAll()
        }
    }
}
