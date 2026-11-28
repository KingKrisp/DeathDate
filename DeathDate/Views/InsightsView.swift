import SwiftUI

/// Dedicated Widgets tab (live widgets only, zero scrolling).
struct WidgetsView: View {
    @EnvironmentObject private var store: LifeProfileStore

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60.0)) { context in
            let snap = store.profile.snapshot(at: context.date)

            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Widgets")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(AppTheme.primaryText)

                    Text("Add live widgets to your Lock Screen, Home Screen, or StandBy Mode.")
                        .font(.system(size: 13.5))
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 4)

                // Primary Countdown Widget Preview
                VStack(spacing: 10) {
                    DeadlineWordmark(size: 16)

                    HStack(spacing: 12) {
                        widgetCountdownColumn(value: String(format: "%02d", snap.yearsLeft), label: "YRS")
                        widgetCountdownColumn(value: String(format: "%02d", snap.daysInYearLeft), label: "DAY")
                        widgetCountdownColumn(value: String(format: "%02d", snap.hoursLeft), label: "HRS")
                        widgetCountdownColumn(value: String(format: "%02d", snap.minutesLeft), label: "MIN")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .padding(.horizontal, 14)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.white.opacity(0.09), lineWidth: 1)
                )

                // Side-by-side preview of Life in Weeks & Year in Days live widgets
                HStack(spacing: 12) {
                    miniWidgetCard(
                        title: "Life in Weeks",
                        footer: "\(snap.percentLivedOneDecimal) to \(snap.estimatedLifespanWholeYears)"
                    ) {
                        LifeWeeksPreviewGrid(snapshot: snap)
                    }

                    miniWidgetCard(
                        title: "Year in Days",
                        footer: "\(snap.daysLeftInYear)d left · \(snap.yearPercentFormatted)"
                    ) {
                        YearDaysPreviewGrid(snapshot: snap)
                    }
                }
                .frame(maxHeight: .infinity)

                // Concise how-to card
                VStack(alignment: .leading, spacing: 7) {
                    Text("How to add")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.primaryText)

                    stepLine("1.", "Touch and hold your Lock Screen or Home Screen.")
                    stepLine("2.", "Tap Customize (Lock Screen) or + (Home Screen).")
                    stepLine("3.", "Search for DeathDate and select any widget.")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppTheme.subtleBorder, lineWidth: 1)
                )
                .padding(.bottom, 6)
            }
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private func widgetCountdownColumn(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 28, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }

    private func miniWidgetCard<Content: View>(
        title: String,
        footer: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText)

            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Text(footer)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(AppTheme.secondaryText)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.subtleBorder, lineWidth: 1)
        )
    }

    private func stepLine(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text(number)
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText)
            Text(text)
                .font(.system(size: 12.5))
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct LifeWeeksPreviewGrid: View {
    let snapshot: LifeCountdownSnapshot
    private let columns = 36

    var body: some View {
        Canvas { context, size in
            let rows = Int(ceil(Double(snapshot.totalWeeks) / Double(columns)))
            let stepX = size.width / CGFloat(columns)
            let stepY = size.height / CGFloat(max(rows, 1))
            let dotSize = max(min(stepX, stepY) * 0.70, 1.3)

            for index in 0..<snapshot.totalWeeks {
                let row = index / columns
                let col = index % columns
                let cx = (CGFloat(col) + 0.5) * stepX
                let cy = (CGFloat(row) + 0.5) * stepY
                let rect = CGRect(x: cx - dotSize / 2, y: cy - dotSize / 2, width: dotSize, height: dotSize)
                let color: Color
                if index < snapshot.weeksLived {
                    color = .white
                } else if index == snapshot.weeksLived {
                    color = AppTheme.highlightOrange
                } else {
                    color = AppTheme.widgetUnlivedDot
                }
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
    }
}

private struct YearDaysPreviewGrid: View {
    let snapshot: LifeCountdownSnapshot
    private let columns = 19

    var body: some View {
        Canvas { context, size in
            let total = snapshot.totalDaysInYear
            let rows = Int(ceil(Double(total) / Double(columns)))
            let stepX = size.width / CGFloat(columns)
            let stepY = size.height / CGFloat(max(rows, 1))
            let dotSize = max(min(stepX, stepY) * 0.66, 1.8)

            for index in 0..<total {
                let row = index / columns
                let col = index % columns
                let cx = (CGFloat(col) + 0.5) * stepX
                let cy = (CGFloat(row) + 0.5) * stepY
                let rect = CGRect(x: cx - dotSize / 2, y: cy - dotSize / 2, width: dotSize, height: dotSize)
                let dayNumber = index + 1
                let color: Color
                if dayNumber < snapshot.dayOfYear {
                    color = .white
                } else if dayNumber == snapshot.dayOfYear {
                    color = AppTheme.highlightOrange
                } else {
                    color = AppTheme.widgetUnlivedDot
                }
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
    }
}
