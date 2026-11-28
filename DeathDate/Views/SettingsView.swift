import SwiftUI

struct RecalculateView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @State private var isGuidedPresented = false
    @State private var isManualAgePresented = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Recalculate your prediction")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .padding(.top, 4)

            Text("Update your answers to get a more accurate estimate based on your lifestyle, health, and country.")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 6)

            recalculateOptionCard(
                icon: "list.bullet.rectangle",
                title: "Guided questions",
                subtitle: "Answer a few questions about your lifestyle, health, and country."
            ) {
                isGuidedPresented = true
            }

            recalculateOptionCard(
                icon: "slider.horizontal.3",
                title: "Set manual age",
                subtitle: "Already know the age you want to use? Set it directly."
            ) {
                isManualAgePresented = true
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .fullScreenCover(isPresented: $isGuidedPresented) {
            OnboardingView(isRecalculating: true)
                .environmentObject(store)
        }
        .fullScreenCover(isPresented: $isManualAgePresented) {
            ManualAgeView()
                .environmentObject(store)
        }
    }

    private func recalculateOptionCard(
        icon: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(AppTheme.primaryText)
                    .frame(width: 26, height: 26)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppTheme.primaryText)

                    Text(subtitle)
                        .font(.system(size: 13.5, weight: .regular))
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.top, 4)
            }
            .padding(18)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppTheme.subtleBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct ManualAgeView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedAge: Int = 80
    @State private var birthDate: Date = Date()
    @State private var didLoad = false

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(AppTheme.primaryText)
                            .frame(width: 32, height: 32, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 16)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Set manual age")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(AppTheme.primaryText)

                    Text("Choose the exact lifespan age you want your countdown to use.")
                        .font(.system(size: 14.5))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding(.horizontal, 24)

                Spacer(minLength: 16)

                Picker("Target Age", selection: $selectedAge) {
                    ForEach(40...120, id: \.self) { age in
                        Text("\(age) years")
                            .font(.title2)
                            .foregroundStyle(AppTheme.primaryText)
                            .tag(age)
                    }
                }
                .pickerStyle(.wheel)
                .colorScheme(.dark)
                .frame(height: 190)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Birth date")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(AppTheme.secondaryText)

                    DatePicker(
                        "Birth Date",
                        selection: $birthDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .tint(.white)
                    .colorScheme(.dark)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppTheme.subtleBorder, lineWidth: 1)
                )
                .padding(.horizontal, 24)
                .padding(.top, 12)

                Spacer(minLength: 24)

                Button {
                    var updated = store.profile
                    updated.birthDate = birthDate
                    updated.useCustomLifespan = true
                    updated.customLifespanYears = Double(selectedAge)
                    store.profile = updated
                    dismiss()
                } label: {
                    Text("Save")
                }
                .buttonStyle(DeadlinePrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            if !didLoad {
                selectedAge = min(max(store.profile.estimatedLifespanWholeYears, 40), 120)
                birthDate = store.profile.birthDate
                didLoad = true
            }
        }
    }
}

struct DeadlineMenuView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @EnvironmentObject private var notifications: NotificationManager
    @Environment(\.dismiss) private var dismiss

    @State private var isDeskClockPresented = false
    @State private var quoteIndex: Int = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
    @State private var testSent = false

    private var currentQuote: StoicQuote {
        StoicQuotes.all[abs(quoteIndex) % StoicQuotes.all.count]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        // StandBy / Desk Clock Mode
                        Button {
                            isDeskClockPresented = true
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "clock")
                                    .font(.system(size: 19))
                                    .foregroundStyle(AppTheme.primaryText)
                                    .frame(width: 26)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text("StandBy / Desk Clock")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(AppTheme.primaryText)
                                    Text("Full-screen live countdown for your desk or bedside.")
                                        .font(.system(size: 13))
                                        .foregroundStyle(AppTheme.secondaryText)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            .padding(18)
                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(AppTheme.subtleBorder, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)

                        // Memento Mori Alerts
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle(
                                isOn: Binding(
                                    get: { notifications.isEnabled },
                                    set: { newValue in
                                        if newValue {
                                            Task { await notifications.requestPermissionAndEnable() }
                                        } else {
                                            notifications.isEnabled = false
                                        }
                                    }
                                )
                            ) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Memento Mori Alerts")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(AppTheme.primaryText)
                                    Text("Gentle daily reminders to live intentionally.")
                                        .font(.system(size: 13))
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                            }
                            .tint(.white)

                            if notifications.isEnabled {
                                Divider().overlay(AppTheme.subtleBorder)

                                DatePicker(
                                    "First reminder",
                                    selection: $notifications.reminderTime,
                                    displayedComponents: .hourAndMinute
                                )
                                .foregroundStyle(AppTheme.primaryText)
                                .tint(.white)

                                HStack {
                                    Text("Frequency")
                                        .foregroundStyle(AppTheme.primaryText)
                                    Spacer()
                                    Picker("Frequency", selection: $notifications.dailyCount) {
                                        Text("1x / day").tag(1)
                                        Text("2x / day").tag(2)
                                        Text("3x / day").tag(3)
                                    }
                                    .pickerStyle(.menu)
                                    .tint(AppTheme.secondaryText)
                                }

                                Button {
                                    Task {
                                        await notifications.sendTestNotification()
                                        testSent = true
                                    }
                                } label: {
                                    Text(testSent ? "Test alert scheduled (3s)" : "Send test alert")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(AppTheme.primaryText)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(AppTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(18)
                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(AppTheme.subtleBorder, lineWidth: 1)
                        )

                        // Philosophy Reflection
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("PHILOSOPHY")
                                    .font(.system(size: 11, weight: .semibold))
                                    .tracking(2)
                                    .foregroundStyle(AppTheme.secondaryText)
                                Spacer()
                                Button {
                                    quoteIndex += 1
                                } label: {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 13))
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                                .buttonStyle(.plain)
                            }

                            Text("\"\(currentQuote.text)\"")
                                .font(.system(size: 15, weight: .regular))
                                .foregroundStyle(AppTheme.primaryText)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("— \(currentQuote.author)")
                                .font(.system(size: 13))
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        .padding(18)
                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(AppTheme.subtleBorder, lineWidth: 1)
                        )

                        // Prediction summary & disclaimer
                        let snap = store.profile.snapshot()
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Estimated lifespan")
                                    .foregroundStyle(AppTheme.secondaryText)
                                Spacer()
                                Text("\(snap.estimatedLifespanWholeYears) years")
                                    .foregroundStyle(AppTheme.primaryText)
                            }
                            .font(.system(size: 14))

                            HStack {
                                Text("Estimated date")
                                    .foregroundStyle(AppTheme.secondaryText)
                                Spacer()
                                Text(snap.targetDate.formatted(date: .abbreviated, time: .omitted))
                                    .foregroundStyle(AppTheme.primaryText)
                            }
                            .font(.system(size: 14))

                            Divider()
                                .overlay(AppTheme.subtleBorder)
                                .padding(.vertical, 4)

                            Text("Deadline is intended for self-improvement, mindfulness, and motivation. Predictions are estimates and not medical advice. All data stays privately on your device.")
                                .font(.caption)
                                .foregroundStyle(AppTheme.mutedText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(18)
                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(AppTheme.subtleBorder, lineWidth: 1)
                        )
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    DeadlineWordmark(size: 18)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.primaryText)
                }
            }
            .fullScreenCover(isPresented: $isDeskClockPresented) {
                DeskClockView()
                    .environmentObject(store)
            }
        }
        .preferredColorScheme(.dark)
    }
}
