import WidgetKit
import SwiftUI

struct LifeProgressWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LifeCountdownEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            Gauge(value: entry.snapshot.progressLived) {
                Text("LIFE")
            } currentValueLabel: {
                Text("\(Int((entry.snapshot.progressLived * 100).rounded()))%")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            .gaugeStyle(.accessoryCircular)
            .containerBackground(.clear, for: .widget)

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("LIFE PROGRESS")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(1)
                    Spacer()
                    Text(entry.snapshot.percentLivedFormatted)
                        .font(.caption2.monospacedDigit().bold())
                }
                ProgressView(value: entry.snapshot.progressLived)
                Text("\(entry.snapshot.weeksRemaining.formatted()) weeks left")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .containerBackground(.clear, for: .widget)

        default:
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 10)
                    Circle()
                        .trim(from: 0, to: entry.snapshot.progressLived)
                        .stroke(AppTheme.accent, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 2) {
                        Text("\(Int((entry.snapshot.progressLived * 100).rounded()))%")
                            .font(.title2.bold().monospacedDigit())
                            .foregroundStyle(AppTheme.primaryText)
                        Text("LIVED")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(1.5)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .padding(8)

                Text("\(entry.snapshot.weeksRemaining.formatted()) wks left")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .containerBackground(AppTheme.background, for: .widget)
        }
    }
}

struct LifeProgressWidget: Widget {
    let kind: String = "LifeProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeCountdownProvider()) { entry in
            LifeProgressWidgetView(entry: entry)
        }
        .configurationDisplayName("Life Progress Ring")
        .description("Track the percentage of your estimated life lived.")
        .supportedFamilies([
            .systemSmall,
            .accessoryCircular,
            .accessoryRectangular
        ])
    }
}
