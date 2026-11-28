import SwiftUI

struct CountdownView: View {
    @EnvironmentObject private var store: LifeProfileStore

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { context in
            let snap = store.profile.snapshot(at: context.date)

            VStack(spacing: 0) {
                Spacer(minLength: 8)

                Text("Time Left to Live")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.bottom, 22)

                VStack(spacing: 6) {
                    countdownRow(value: String(format: "%02d", snap.yearsLeft), unit: "YRS")
                    countdownRow(value: String(format: "%02d", snap.daysInYearLeft), unit: "DAY")
                    countdownRow(value: String(format: "%02d", snap.hoursLeft), unit: "HRS")
                    countdownRow(value: String(format: "%02d", snap.minutesLeft), unit: "MIN")
                    countdownRow(value: String(format: "%02d", snap.secondsLeft), unit: "SEC")
                }

                Spacer(minLength: 16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 24)
        }
    }

    private func countdownRow(value: String, unit: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(value)
                .font(.system(size: 62, weight: .semibold, design: .default))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)

            Text(unit)
                .font(.system(size: 25, weight: .medium, design: .default))
                .foregroundStyle(AppTheme.secondaryText)
        }
    }
}

struct DeskClockView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            TimelineView(.periodic(from: .now, by: 1.0)) { context in
                let snap = store.profile.snapshot(at: context.date)

                VStack(spacing: 28) {
                    DeadlineWordmark(size: 26)

                    HStack(spacing: 28) {
                        deskUnit(value: String(format: "%02d", snap.yearsLeft), label: "YRS")
                        deskUnit(value: String(format: "%02d", snap.daysInYearLeft), label: "DAY")
                        deskUnit(value: String(format: "%02d", snap.hoursLeft), label: "HRS")
                        deskUnit(value: String(format: "%02d", snap.minutesLeft), label: "MIN")
                        deskUnit(value: String(format: "%02d", snap.secondsLeft), label: "SEC")
                    }

                    Text("Tap anywhere to exit")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText.opacity(0.6))
                        .padding(.top, 12)
                }
                .padding(24)
            }
        }
        .statusBarHidden(true)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onTapGesture {
            dismiss()
        }
    }

    private func deskUnit(value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 46, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(AppTheme.secondaryText)
        }
    }
}
