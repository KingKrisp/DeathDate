import WidgetKit
import SwiftUI

struct LifeCountdownEntry: TimelineEntry {
    let date: Date
    let snapshot: LifeCountdownSnapshot
}

struct LifeCountdownProvider: TimelineProvider {
    func placeholder(in context: Context) -> LifeCountdownEntry {
        let profile = LifeProfile()
        let now = Date()
        return LifeCountdownEntry(
            date: now,
            snapshot: profile.snapshot(at: now)
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (LifeCountdownEntry) -> Void) {
        let profile = LifeProfileStore.load()
        let now = Date()
        completion(
            LifeCountdownEntry(
                date: now,
                snapshot: profile.snapshot(at: now)
            )
        )
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LifeCountdownEntry>) -> Void) {
        let profile = LifeProfileStore.load()
        let now = Date()
        let calendar = Calendar.current

        // Align to minute boundaries for the next 60 minutes so YRS / DAY / HRS / MIN stay accurate
        let startOfMinute = calendar.date(
            from: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: now)
        ) ?? now

        var entries: [LifeCountdownEntry] = []
        for minuteOffset in 0..<60 {
            if let entryDate = calendar.date(byAdding: .minute, value: minuteOffset, to: startOfMinute) {
                entries.append(
                    LifeCountdownEntry(
                        date: entryDate,
                        snapshot: profile.snapshot(at: entryDate)
                    )
                )
            }
        }

        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
}

struct LifeCountdownWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LifeCountdownEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            accessoryCircularView
        case .accessoryRectangular:
            accessoryRectangularView
        case .accessoryInline:
            accessoryInlineView
        case .systemSmall:
            systemSmallView
        case .systemMedium:
            systemMediumView
        case .systemLarge:
            systemLargeView
        default:
            systemMediumView
        }
    }

    private var accessoryCircularView: some View {
        VStack(spacing: 1) {
            TombstoneShape()
                .fill(.primary)
                .frame(width: 11, height: 13)

            Text("\(entry.snapshot.yearsLeft)")
                .font(.system(size: 16, weight: .semibold))
                .monospacedDigit()
                .minimumScaleFactor(0.7)

            Text("YRS")
                .font(.system(size: 8, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .containerBackground(.clear, for: .widget)
    }

    private var accessoryRectangularView: some View {
        VStack(spacing: 4) {
            DeadlineWordmark(size: 11)

            HStack(spacing: 6) {
                lockUnit(value: "\(entry.snapshot.yearsLeft)", label: "YRS")
                lockUnit(value: "\(entry.snapshot.daysInYearLeft)", label: "DAY")
                lockUnit(value: String(format: "%02d", entry.snapshot.hoursLeft), label: "HRS")
                lockUnit(value: String(format: "%02d", entry.snapshot.minutesLeft), label: "MIN")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(.clear, for: .widget)
    }

    private func lockUnit(value: String, label: String) -> some View {
        VStack(spacing: 1) {
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.system(size: 8, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var accessoryInlineView: some View {
        Text("\(entry.snapshot.yearsLeft)Y \(entry.snapshot.daysInYearLeft)D \(String(format: "%02d", entry.snapshot.hoursLeft))H left")
            .monospacedDigit()
            .containerBackground(.clear, for: .widget)
    }

    private var systemSmallView: some View {
        VStack(spacing: 10) {
            DeadlineWordmark(size: 13)

            VStack(spacing: 2) {
                smallRow(value: String(format: "%02d", entry.snapshot.yearsLeft), unit: "YRS")
                smallRow(value: String(format: "%02d", entry.snapshot.daysInYearLeft), unit: "DAY")
                smallRow(value: String(format: "%02d", entry.snapshot.hoursLeft), unit: "HRS")
                smallRow(value: String(format: "%02d", entry.snapshot.minutesLeft), unit: "MIN")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(AppTheme.background, for: .widget)
    }

    private func smallRow(value: String, unit: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(value)
                .font(.system(size: 20, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
            Text(unit)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    private var systemMediumView: some View {
        VStack(spacing: 14) {
            DeadlineWordmark(size: 18)

            HStack(spacing: 14) {
                mediumColumn(value: String(format: "%02d", entry.snapshot.yearsLeft), label: "YRS")
                mediumColumn(value: String(format: "%02d", entry.snapshot.daysInYearLeft), label: "DAY")
                mediumColumn(value: String(format: "%02d", entry.snapshot.hoursLeft), label: "HRS")
                mediumColumn(value: String(format: "%02d", entry.snapshot.minutesLeft), label: "MIN")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 6)
        .containerBackground(AppTheme.background, for: .widget)
    }

    private func mediumColumn(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 32, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(AppTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }

    private var systemLargeView: some View {
        VStack(spacing: 16) {
            DeadlineWordmark(size: 19)

            Text("Time Left to Live")
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)

            VStack(spacing: 6) {
                largeRow(value: String(format: "%02d", entry.snapshot.yearsLeft), unit: "YRS")
                largeRow(value: String(format: "%02d", entry.snapshot.daysInYearLeft), unit: "DAY")
                largeRow(value: String(format: "%02d", entry.snapshot.hoursLeft), unit: "HRS")
                largeRow(value: String(format: "%02d", entry.snapshot.minutesLeft), unit: "MIN")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(AppTheme.background, for: .widget)
    }

    private func largeRow(value: String, unit: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(value)
                .font(.system(size: 40, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
            Text(unit)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(AppTheme.secondaryText)
        }
    }
}

struct LifeCountdownWidget: Widget {
    let kind: String = "LifeCountdownWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeCountdownProvider()) { entry in
            LifeCountdownWidgetView(entry: entry)
        }
        .configurationDisplayName("Deadline Countdown")
        .description("Live countdown of your remaining years, days, hours, and minutes.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}
