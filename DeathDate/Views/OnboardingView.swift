import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @Environment(\.dismiss) private var dismiss

    let isRecalculating: Bool

    @State private var draft: LifeProfile = LifeProfile()
    @State private var step: Int = 0
    @State private var didInitialize = false

    private var minStep: Int { isRecalculating ? 1 : 0 }
    private var maxStep: Int { 14 }

    private var progressFraction: Double {
        let clamped = min(max(step, 1), maxStep)
        return Double(clamped) / Double(maxStep)
    }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                if step > 0 {
                    topProgressBar
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                        .padding(.bottom, 20)
                }

                Group {
                    switch step {
                    case 0:
                        welcomeStep
                    case 1:
                        birthDateStep
                    case 2:
                        countryStep
                    case 3:
                        singleChoiceStep(
                            title: "What is your biological sex?",
                            subtitle: "Used to adjust your statistical baseline.",
                            options: BiologicalSex.allCases,
                            selection: $draft.biologicalSex
                        )
                    case 4:
                        singleChoiceStep(
                            title: "What is your body weight range?",
                            subtitle: "BMI strongly affects long-term metabolic health.",
                            options: BodyMassCategory.allCases,
                            selection: $draft.bodyMass
                        )
                    case 5:
                        singleChoiceStep(
                            title: "Blood pressure & health?",
                            subtitle: "Cardiometabolic health is a top longevity factor.",
                            options: CardiometabolicHealth.allCases,
                            selection: $draft.cardiometabolic
                        )
                    case 6:
                        singleChoiceStep(
                            title: "Family longevity?",
                            subtitle: "Genetics and early-onset history in close relatives.",
                            options: FamilyLongevity.allCases,
                            selection: $draft.familyLongevity
                        )
                    case 7:
                        singleChoiceStep(
                            title: "Do you smoke?",
                            subtitle: "Select the option that best describes you.",
                            options: SmokingHabit.allCases,
                            selection: $draft.smoking
                        )
                    case 8:
                        singleChoiceStep(
                            title: "How often do you exercise?",
                            subtitle: "Include workouts, sports, or brisk walks.",
                            options: ExerciseLevel.allCases,
                            selection: $draft.exercise
                        )
                    case 9:
                        singleChoiceStep(
                            title: "How much do you sleep?",
                            subtitle: "Average hours per night.",
                            options: SleepQuality.allCases,
                            selection: $draft.sleep
                        )
                    case 10:
                        singleChoiceStep(
                            title: "How would you describe your diet?",
                            subtitle: "Choose what matches most days.",
                            options: DietQuality.allCases,
                            selection: $draft.diet
                        )
                    case 11:
                        singleChoiceStep(
                            title: "How often do you drink alcohol?",
                            subtitle: "Be honest for a more realistic estimate.",
                            options: AlcoholIntake.allCases,
                            selection: $draft.alcohol
                        )
                    case 12:
                        singleChoiceStep(
                            title: "What is your stress level?",
                            subtitle: "Your typical day-to-day stress.",
                            options: StressLevel.allCases,
                            selection: $draft.stress
                        )
                    case 13:
                        singleChoiceStep(
                            title: "How strong is your social circle?",
                            subtitle: "Social connection has a major impact on longevity.",
                            options: SocialConnection.allCases,
                            selection: $draft.socialConnection
                        )
                    default:
                        summaryStep
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Button(action: handleContinue) {
                    Text(primaryButtonTitle)
                }
                .buttonStyle(DeadlinePrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 22)
            }
        }
        .onAppear {
            if !didInitialize {
                draft = store.profile
                step = isRecalculating ? 1 : 0
                didInitialize = true
            }
        }
    }

    private var primaryButtonTitle: String {
        switch step {
        case 0: return "Get Started"
        case maxStep: return isRecalculating ? "Save Prediction" : "Continue"
        default: return "Continue"
        }
    }

    private var topProgressBar: some View {
        HStack(spacing: 14) {
            Button {
                if step <= minStep {
                    if isRecalculating {
                        dismiss()
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        step -= 1
                    }
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(AppTheme.primaryText)
                    .frame(width: 28, height: 28, alignment: .leading)
            }
            .buttonStyle(.plain)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.16))
                    Capsule()
                        .fill(Color.white)
                        .frame(width: max(geo.size.width * progressFraction, 12))
                        .animation(.easeInOut(duration: 0.22), value: progressFraction)
                }
            }
            .frame(height: 4)
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 22) {
            Spacer()

            TombstoneShape()
                .fill(AppTheme.primaryText)
                .frame(width: 68, height: 78)

            Text("DEADLINE")
                .font(.system(size: 34, weight: .black))
                .tracking(2)
                .foregroundStyle(AppTheme.primaryText)

            Text("Live life with intention")
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)

            Spacer()
        }
        .padding(.horizontal, 28)
    }

    private var birthDateStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("When were you born?")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .padding(.horizontal, 24)

            Spacer(minLength: 16)

            DatePicker(
                "Birth Date",
                selection: $draft.birthDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .colorScheme(.dark)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 12)

            Spacer(minLength: 32)
        }
    }

    private var countryStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Where do you live?")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppTheme.primaryText)

                Text("Used as your baseline life expectancy.")
                    .font(.system(size: 14.5))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(.horizontal, 24)

            Spacer(minLength: 16)

            Picker("Country", selection: $draft.country) {
                ForEach(CountryRegion.allCases) { region in
                    Text(region.rawValue)
                        .foregroundStyle(AppTheme.primaryText)
                        .tag(region)
                }
            }
            .pickerStyle(.wheel)
            .colorScheme(.dark)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)

            Spacer(minLength: 32)
        }
    }

    private func singleChoiceStep<T: Hashable & Identifiable & RawRepresentable>(
        title: String,
        subtitle: String,
        options: [T],
        selection: Binding<T>
    ) -> some View where T.RawValue == String {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(AppTheme.primaryText)
                    .minimumScaleFactor(0.85)

                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(.horizontal, 24)

            VStack(spacing: 10) {
                ForEach(options) { option in
                    optionCard(
                        title: option.rawValue,
                        isSelected: selection.wrappedValue == option
                    ) {
                        selection.wrappedValue = option
                    }
                }
            }
            .padding(.horizontal, 24)

            Spacer(minLength: 0)
        }
    }

    private func optionCard(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 15.5, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(AppTheme.primaryText)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 10)

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(AppTheme.primaryText)
                } else {
                    Circle()
                        .stroke(Color.white.opacity(0.22), lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 15)
            .background(
                isSelected ? AppTheme.surfaceElevated : AppTheme.surface,
                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(isSelected ? Color.white.opacity(0.75) : AppTheme.subtleBorder, lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var summaryStep: some View {
        let previewProfile: LifeProfile = {
            var copy = draft
            copy.useCustomLifespan = false
            return copy
        }()
        let snap = previewProfile.snapshot()

        return VStack(alignment: .leading, spacing: 14) {
            Text("Your estimated deadline")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)

            Text("Calculated from your country, age survival curve, health, family history, and lifestyle.")
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 10)

            VStack(spacing: 14) {
                Text("\(snap.estimatedLifespanWholeYears)")
                    .font(.system(size: 74, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(AppTheme.primaryText)

                Text("ESTIMATED LIFESPAN (YEARS)")
                    .font(.system(size: 11.5, weight: .semibold))
                    .tracking(2)
                    .foregroundStyle(AppTheme.secondaryText)

                Divider()
                    .overlay(AppTheme.subtleBorder)
                    .padding(.vertical, 4)

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Estimated date")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                        Text(snap.targetDate.formatted(date: .abbreviated, time: .omitted))
                            .font(.headline)
                            .foregroundStyle(AppTheme.primaryText)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Days remaining")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                        Text(snap.totalDaysLeft.formatted())
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(AppTheme.primaryText)
                    }
                }
            }
            .padding(22)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(AppTheme.subtleBorder, lineWidth: 1)
            )

            Text("For mindfulness and motivation only — not medical advice.")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 6)

            Spacer(minLength: 16)
        }
        .padding(.horizontal, 24)
    }

    private func handleContinue() {
        if step < maxStep {
            withAnimation(.easeInOut(duration: 0.2)) {
                step += 1
            }
        } else {
            draft.useCustomLifespan = false
            draft.hasCompletedOnboarding = true
            store.profile = draft
            if isRecalculating {
                dismiss()
            }
        }
    }
}
