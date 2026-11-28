import WidgetKit
import SwiftUI

struct LifeProgressWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LifeCountdownEntry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 4) {
                lifeWeeksCanvas(columns: 52, highlightCurrent: true)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                Text("\(entry.snapshot.percentLivedOneDecimal) to \(entry.snapshot.estimatedLifespanWholeYears)")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .containerBackground(.clear, for: .widget)

        case .accessoryCircular:
            Gauge(value: entry.snapshot.progressLived) {
                Text("LIFE")
            } currentValueLabel: {
                Text("\(Int((entry.snapshot.progressLived * 100).rounded()))%")
                    .font(.system(size: 13, weight: .semibold))
                    .monospacedDigit()
            }
            .gaugeStyle(.accessoryCircular)
            .containerBackground(.clear, for: .widget)

        case .systemLarge:
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    DeadlineWordmark(size: 14)
                    Spacer()
                    Text("\(entry.snapshot.percentLivedOneDecimal) to \(entry.snapshot.estimatedLifespanWholeYears)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppTheme.secondaryText)
                }

                lifeWeeksCanvas(columns: 52, highlightCurrent: true)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(2)
            .containerBackground(AppTheme.background, for: .widget)

        default:
            VStack(spacing: 8) {
                lifeWeeksCanvas(columns: family == .systemMedium ? 52 : 36, highlightCurrent: true)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                Text("\(entry.snapshot.percentLivedOneDecimal) to \(entry.snapshot.estimatedLifespanWholeYears)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(2)
            .containerBackground(AppTheme.background, for: .widget)
        }
    }

    private func lifeWeeksCanvas(columns: Int, highlightCurrent: Bool) -> some View {
        let total = entry.snapshot.totalWeeks
        let lived = entry.snapshot.weeksLived

        return Canvas { context, size in
            let rows = Int(ceil(Double(total) / Double(columns)))
            let stepX = size.width / CGFloat(columns)
            let stepY = size.height / CGFloat(max(rows, 1))
            let dotSize = max(min(stepX, stepY) * 0.68, 1.2)

            for index in 0..<total {
                let row = index / columns
                let col = index % columns
                let cx = (CGFloat(col) + 0.5) * stepX
                let cy = (CGFloat(row) + 0.5) * stepY
                let rect = CGRect(
                    x: cx - dotSize / 2,
                    y: cy - dotSize / 2,
                    width: dotSize,
                    height: dotSize
                )
                let color: Color
                if index < lived {
                    color = .white
                } else if highlightCurrent && index == lived {
                    color = AppTheme.highlightOrange
                } else {
                    color = family == .accessoryRectangular ? Color.primary.opacity(0.35) : AppTheme.widgetUnlivedDot
                }
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
    }
}

struct LifeProgressWidget: Widget {
    let kind: String = "LifeProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeCountdownProvider()) { entry in
            LifeProgressWidgetView(entry: entry)
        }
        .configurationDisplayName("Life in Weeks")
        .description("Visualise every week of your estimated life as a minimalist grid.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular
        ])
    }
}

struct YearInDaysWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LifeCountdownEntry

    var body: some View {
        let snap = entry.snapshot
        let columns = family == .systemMedium ? 28 : 19

        VStack(spacing: 8) {
            Canvas { context, size in
                let total = snap.totalDaysInYear
                let rows = Int(ceil(Double(total) / Double(columns)))
                let stepX = size.width / CGFloat(columns)
                let stepY = size.height / CGFloat(max(rows, 1))
                let dotSize = max(min(stepX, stepY) * 0.65, 2.0)

                for index in 0..<total {
                    let row = index / columns
                    let col = index % columns
                    let cx = (CGFloat(col) + 0.5) * stepX
                    let cy = (CGFloat(row) + 0.5) * stepY
                    let rect = CGRect(
                        x: cx - dotSize / 2,
                        y: cy - dotSize / 2,
                        width: dotSize,
                        height: dotSize
                    )
                    let dayNumber = index + 1
                    let color: Color
                    if dayNumber < snap.dayOfYear {
                        color = .white
                    } else if dayNumber == snap.dayOfYear {
                        color = AppTheme.highlightOrange
                    } else {
                        color = family == .accessoryRectangular ? Color.primary.opacity(0.35) : AppTheme.widgetUnlivedDot
                    }
                    context.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 4) {
                Text("\(snap.daysLeftInYear)d left")
                    .foregroundStyle(AppTheme.highlightOrange)
                Text("· \(snap.yearPercentFormatted)")
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .font(.system(size: 10, weight: .medium))
        }
        .padding(2)
        .containerBackground(family == .accessoryRectangular ? Color.clear : AppTheme.background, for: .widget)
    }
}

struct YearInDaysWidget: Widget {
    let kind: String = "YearInDaysWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeCountdownProvider()) { entry in
            YearInDaysWidgetView(entry: entry)
        }
        .configurationDisplayName("Year in Days")
        .description("Track every day of the current year at a glance.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryRectangular
        ])
    }
}
