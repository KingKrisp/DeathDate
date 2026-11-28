import SwiftUI
import WidgetKit

struct SettingsView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @EnvironmentObject private var notifications: NotificationManager
    @State private var showTestSentBanner = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Details") {
                    DatePicker(
                        "Birth Date",
                        selection: $store.profile.birthDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )

                    Toggle("Custom Lifespan Target", isOn: $store.profile.useCustomLifespan)
                        .tint(AppTheme.accent)

                    if store.profile.useCustomLifespan {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Target Age")
                                Spacer()
                                Text("\(Int(store.profile.customLifespanYears.rounded())) years")
                                    .foregroundStyle(AppTheme.accent)
                                    .monospacedDigit()
                            }
                            Slider(value: $store.profile.customLifespanYears, in: 30...110, step: 1)
                                .tint(AppTheme.accent)
                        }
                    } else {
                        HStack {
                            Text("Estimated Lifespan")
                            Spacer()
                            Text("\(Int(store.profile.estimatedLifespanYears.rounded())) years")
                                .foregroundStyle(AppTheme.accent)
                                .monospacedDigit()
                        }
                    }
                }

                if !store.profile.useCustomLifespan {
                    Section("Lifestyle Factors") {
                        Picker("Smoking", selection: $store.profile.smoking) {
                            ForEach(SmokingHabit.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Exercise", selection: $store.profile.exercise) {
                            ForEach(ExerciseLevel.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Sleep", selection: $store.profile.sleep) {
                            ForEach(SleepQuality.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Diet", selection: $store.profile.diet) {
                            ForEach(DietQuality.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Stress", selection: $store.profile.stress) {
                            ForEach(StressLevel.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Alcohol", selection: $store.profile.alcohol) {
                            ForEach(AlcoholIntake.allCases) { Text($0.rawValue).tag($0) }
                        }
                    }
                }

                Section("Memento Mori Alerts") {
                    Toggle("Daily Reminders", isOn: Binding(
                        get: { notifications.isEnabled },
                        set: { newValue in
                            if newValue {
                                Task { await notifications.requestPermissionAndEnable() }
                            } else {
                                notifications.isEnabled = false
                            }
                        }
                    ))
                    .tint(AppTheme.accent)

                    if notifications.isEnabled {
                        DatePicker("First Alert Time", selection: $notifications.reminderTime, displayedComponents: .hourAndMinute)

                        Picker("Frequency", selection: $notifications.dailyCount) {
                            Text("1x / day").tag(1)
                            Text("2x / day").tag(2)
                            Text("3x / day").tag(3)
                        }

                        Button("Send Test Alert (3s)") {
                            Task {
                                await notifications.sendTestNotification()
                                showTestSentBanner = true
                            }
                        }
                        .foregroundStyle(AppTheme.accent)
                    }
                }

                Section("Widgets & StandBy") {
                    Button("Refresh All Widgets Now") {
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                    .foregroundStyle(AppTheme.accent)

                    Text("Add DeathDate widgets to your Lock Screen, Home Screen, or iOS StandBy mode by long-pressing the screen, tapping +, and searching for DeathDate.")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }

                Section("Disclaimer") {
                    Text("DeathDate is intended for mindfulness, stoic reflection, and motivation only. Lifespan estimates are not medical advice. All data stays 100% on your device.")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Test Alert Scheduled", isPresented: $showTestSentBanner) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Lock your screen or switch apps—your Memento Mori reminder will arrive in 3 seconds.")
            }
        }
    }
}
