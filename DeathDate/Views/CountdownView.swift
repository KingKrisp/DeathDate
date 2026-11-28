import SwiftUI

struct CountdownView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @State private var isStandByClockPresented = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                TimelineView(.periodic(from: .now, by: 1.0)) { context in
                    let snap = store.profile.snapshot(at: context.date)
                    let quote = StoicQuotes.quoteOfTheDay(for: context.date)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            heroDaysCard(snap: snap)
                            liveClockGrid(snap: snap)
                            lifeProgressCard(snap: snap)
                            dailyQuoteCard(quote: quote)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                }
            }
            .navigationTitle("DeathDate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isStandByClockPresented = true
                    } label: {
                        Image(systemName: "clock.badge.checkmark")
                            .foregroundStyle(AppTheme.primaryText)
                    }
                    .accessibilityLabel("Desk Clock Mode")
                }
            }
            .fullScreenCover(isPresented: $isStandByClockPresented) {
                DeskClockView()
                    .environmentObject(store)
            }
        }
    }

    private func heroDaysCard(snap: LifeCountdownSnapshot) -> some View {
        VStack(spacing: 8) {
            Text("DAYS REMAINING")
                .font(.caption.weight(.semibold))
                .tracking(3)
                .foregroundStyle(AppTheme.secondaryText)

            Text(snap.totalDaysLeft.formatted())
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text("Estimated target: \(snap.targetDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 16)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AppTheme.subtleBorder, lineWidth: 1)
        )
    }

    private func liveClockGrid(snap: LifeCountdownSnapshot) -> some View {
        HStack(spacing: 10) {
            timeUnitTile(value: snap.yearsLeft, label: "YRS")
            timeUnitTile(value: snap.daysInYearLeft, label: "DAYS")
            timeUnitTile(value: snap.hoursLeft, label: "HRS", padTwo: true)
            timeUnitTile(value: snap.minutesLeft, label: "MIN", padTwo: true)
            timeUnitTile(value: snap.secondsLeft, label: "SEC", padTwo: true, highlight: true)
        }
    }

    private func timeUnitTile(value: Int, label: String, padTwo: Bool = false, highlight: Bool = false) -> some View {
        VStack(spacing: 4) {
            Text(padTwo ? String(format: "%02d", value) : "\(value)")
                .font(.system(size: 22, weight: .bold, design: .monospaced))
                .foregroundStyle(highlight ? AppTheme.accent : AppTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppTheme.subtleBorder, lineWidth: 1)
        )
    }

    private func lifeProgressCard(snap: LifeCountdownSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("LIFE ELAPSED")
                    .font(.caption.weight(.semibold))
                    .tracking(2)
                    .foregroundStyle(AppTheme.secondaryText)
                Spacer()
                Text(snap.percentLivedPreciseFormatted)
                    .font(.footnote.monospacedDigit().weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(AppTheme.accent)
                        .frame(width: max(geo.size.width * snap.progressLived, 4))
                }
            }
            .frame(height: 8)

            HStack {
                Text("\(snap.weeksLived.formatted()) weeks lived")
                Spacer()
                Text("\(snap.weeksRemaining.formatted()) weeks left")
            }
            .font(.caption)
            .foregroundStyle(AppTheme.secondaryText)
        }
        .padding(18)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.subtleBorder, lineWidth: 1)
        )
    }

    private func dailyQuoteCard(quote: StoicQuote) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("MEMENTO MORI")
                .font(.caption2.weight(.semibold))
                .tracking(2.5)
                .foregroundStyle(AppTheme.accent)

            Text("\"\(quote.text)\"")
                .font(.callout.italic())
                .foregroundStyle(AppTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            Text("— \(quote.author)")
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.subtleBorder, lineWidth: 1)
        )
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
                VStack(spacing: 16) {
                    Text("TIME REMAINING")
                        .font(.caption.weight(.semibold))
                        .tracking(4)
                        .foregroundStyle(AppTheme.secondaryText)

                    Text("\(snap.totalDaysLeft.formatted()) DAYS")
                        .font(.system(size: 52, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(AppTheme.primaryText)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)

                    Text(
                        String(
                            format: "%02d:%02d:%02d",
                            snap.hoursLeft,
                            snap.minutesLeft,
                            snap.secondsLeft
                        )
                    )
                    .font(.system(size: 44, weight: .light, design: .monospaced))
                    .foregroundStyle(AppTheme.accent)

                    Text("Tap anywhere to exit Desk Clock")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.secondaryText.opacity(0.6))
                        .padding(.top, 24)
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
}
