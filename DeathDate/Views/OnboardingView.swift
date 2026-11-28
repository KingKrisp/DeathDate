import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @State private var step: Int = 0

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                if step == 0 {
                    welcomeStep
                } else if step == 1 {
                    birthDateStep
                } else {
                    lifestyleStep
                }

                Spacer()

                VStack(spacing: 12) {
                    Button {
                        if step < 2 {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                step += 1
                            }
                        } else {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                store.profile.hasCompletedOnboarding = true
                            }
                        }
                    } label: {
                        Text(step == 2 ? "Start Countdown" : "Continue")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    if step > 0 {
                        Button("Back") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                step -= 1
                            }
                        }
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "hourglass")
                .font(.system(size: 56, weight: .ultraLight))
                .foregroundStyle(AppTheme.accent)

            Text("DEATHDATE")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .tracking(6)
                .foregroundStyle(AppTheme.primaryText)

            Text("Make the days count.")
                .font(.title3.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)

            Text("A minimalist memento mori companion to keep your remaining time in view—with Lock Screen, Home Screen, and StandBy widgets. Zero subscriptions.")
                .font(.body)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 8)
        }
    }

    private var birthDateStep: some View {
        VStack(spacing: 20) {
            Text("When were you born?")
                .font(.title2.bold())
                .foregroundStyle(AppTheme.primaryText)

            Text("Used only on-device to estimate your life countdown.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)

            DatePicker(
                "Birth Date",
                selection: $store.profile.birthDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .colorScheme(.dark)
        }
        .padding(.horizontal, 24)
    }

    private var lifestyleStep: some View {
        ScrollView {
            VStack(spacing: 18) {
                Text("Lifestyle Estimate")
                    .font(.title2.bold())
                    .foregroundStyle(AppTheme.primaryText)

                Text("Estimated lifespan: \(Int(store.profile.estimatedLifespanYears.rounded())) years")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(AppTheme.accent)

                VStack(spacing: 12) {
                    pickerRow("Smoking", selection: $store.profile.smoking)
                    pickerRow("Exercise", selection: $store.profile.exercise)
                    pickerRow("Sleep", selection: $store.profile.sleep)
                    pickerRow("Diet", selection: $store.profile.diet)
                    pickerRow("Stress", selection: $store.profile.stress)
                    pickerRow("Alcohol", selection: $store.profile.alcohol)
                }
                .padding(16)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppTheme.subtleBorder, lineWidth: 1)
                )

                Text("For mindfulness & motivation only — not medical advice.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(.horizontal, 24)
        }
    }

    private func pickerRow<T: Hashable & CaseIterable & Identifiable & RawRepresentable>(
        _ title: String,
        selection: Binding<T>
    ) -> some View where T.RawValue == String, T.AllCases: RandomAccessCollection {
        HStack {
            Text(title)
                .foregroundStyle(AppTheme.primaryText)
            Spacer()
            Picker(title, selection: selection) {
                ForEach(T.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.menu)
            .tint(AppTheme.secondaryText)
        }
    }
}
