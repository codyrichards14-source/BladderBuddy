import SwiftUI

struct LogSessionView: View {
    @EnvironmentObject var reminderManager: ReminderManager
    @EnvironmentObject var sessionStore: SessionStore
    @Environment(\.dismiss) var dismiss

    @State private var date: Date = Date()
    @State private var recordVolume: Bool = false
    @State private var volumeMl: Int = 300
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Date & Time") {
                    DatePicker(
                        "When",
                        selection: $date,
                        in: ...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }

                Section {
                    Toggle("Record Output Volume", isOn: $recordVolume.animation())

                    if recordVolume {
                        VStack(spacing: 12) {
                            HStack {
                                Text("\(volumeMl) mL")
                                    .font(.system(.title, design: .rounded, weight: .bold))
                                    .foregroundStyle(.teal)
                                    .monospacedDigit()
                                    .frame(minWidth: 110, alignment: .leading)
                                Stepper("", value: $volumeMl, in: 0...1500, step: 25)
                                    .labelsHidden()
                            }

                            Slider(
                                value: Binding(
                                    get: { Double(volumeMl) },
                                    set: { volumeMl = (Int($0) / 25) * 25 }
                                ),
                                in: 0...1500
                            )
                            .tint(.teal)

                            HStack {
                                Text("0 mL")
                                Spacer()
                                Text("750 mL")
                                Spacer()
                                Text("1500 mL")
                            }
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Output Volume")
                } footer: {
                    if recordVolume {
                        Text("Normal catheterization output is typically 300–500 mL.")
                    }
                }

                Section("Notes") {
                    TextField("Optional notes (e.g. leakage, discomfort)…", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Log Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let session = CathSession(
            date: date,
            volumeMl: recordVolume ? volumeMl : nil,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        sessionStore.add(session)

        // Auto-schedule next reminder after logging
        let settings = ReminderManager.loadSettings()
        if settings.isEnabled {
            reminderManager.scheduleReminder(settings: settings)
        }

        dismiss()
    }
}
