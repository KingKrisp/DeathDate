import WidgetKit
import SwiftUI

struct LifeCountdownEntry: TimelineEntry {
    let date: Date
    let snapshot: LifeCountdownSnapshot
    let quote: StoicQuote
}

struct LifeCountdownProvider: TimelineProvider {
    func placeholder(in context: Context) -> LifeCountdownEntry {
        let profile = LifeProfile()
        let now = Date()
        return LifeCountdownEntry(
            date: now,
            snapshot: profile.snapshot(at: now),
            quote: StoicQuotes.quoteOfTheDay(for: now)
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (LifeCountdownEntry) -> Void) {
        let profile = LifeProfileStore.load()
        let now = Date()
        completion(
            LifeCountdownEntry(
                date: now,
                snapshot: profile.snapshot(at: now),
                quote: StoicQuotes.quoteOfTheDay(for: now)
            )
        )
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LifeCountdownEntry>) -> Void) {
        let profile = LifeProfileStore.load()
        let now = Date()
        let calendar = Calendar.current

        var entries: [LifeCountdownEntry] = []

        // Generate hourly entries for the next 24 hours so days left & progress stay accurate automatically
        for hourOffset in 0..<24 {
            if let entryDate = calendar.date(byAdding: .hour, value: hourOffset, to: now) {
                entries.append(
                    LifeCountdownEntry(
                        date: entryDate,
                        snapshot: profile.snapshot(at: entryDate),
                        quote: StoicQuotes.quoteOfTheDay(for: entryDate)
                    )
                )
            }
        }

        // Also ensure an exact midnight refresh for the day rollover
        if let tomorrowStart = calendar.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0, second: 5),
            matchingPolicy: .nextTime
        ) {
            entries.append(
                LifeCountdownEntry(
                    date: tomorrowStart,
                    snapshot: profile.snapshot(at: tomorrowStart),
                    quote: StoicQuotes.quoteOfTheDay(for: tomorrowStart)
                )
            )
        }

        entries.sort { $0.date < $1.date }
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
            systemSmallView
        }
    }

    private var accessoryCircularView: some View {
        Gauge(value: entry.snapshot.progressLived) {
            Image(systemName: "hourglass")
        } currentValueLabel: {
            Text("\(entry.snapshot.totalDaysLeft)")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
        }
        .gaugeStyle(.accessoryCircular)
        .containerBackground(.clear, for: .widget)
    }

    private var accessoryRectangularView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "hourglass")
                    .font(.caption2)
                Text("DAYS LEFT")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1)
            }
            .foregroundStyle(.secondary)

            Text(entry.snapshot.totalDaysLeft.formatted())
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .monospacedDigit()

            ProgressView(value: entry.snapshot.progressLived)
                .tint(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(.clear, for: .widget)
    }

    private var accessoryInlineView: some View {
        Label("\(entry.snapshot.totalDaysLeft.formatted()) days left", systemImage: "hourglass")
            .containerBackground(.clear, for: .widget)
    }

    private var systemSmallView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "hourglass")
                    .font(.caption)
                    .foregroundStyle(AppTheme.accent)
                Spacer()
                Text(entry.snapshot.percentLivedFormatted)
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Spacer()

            Text(entry.snapshot.totalDaysLeft.formatted())
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text("DAYS LEFT")
                .font(.system(size: 10, weight: .semibold))
                .tracking(2)
                .foregroundStyle(AppTheme.secondaryText)

            ProgressView(value: entry.snapshot.progressLived)
                .tint(AppTheme.accent)
        }
        .padding(4)
        .containerBackground(AppTheme.background, for: .widget)
    }

    private var systemMediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "hourglass")
                        .font(.caption)
                        .foregroundStyle(AppTheme.accent)
                    Text("MEMENTO MORI")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(1.8)
                        .foregroundStyle(AppTheme.secondaryText)
                }

                Spacer()

                Text(entry.snapshot.totalDaysLeft.formatted())
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(AppTheme.primaryText)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                Text("\(entry.snapshot.yearsLeft)y \(entry.snapshot.daysInYearLeft)d remaining")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Divider().overlay(AppTheme.subtleBorder)

            VStack(alignment: .leading, spacing: 8) {
                Text("\"\(entry.quote.text)\"")
                    .font(.caption)
                    .foregroundStyle(AppTheme.primaryText.opacity(0.9))
                    .lineLimit(4)

                Spacer()

                Text("— \(entry.quote.author)")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .padding(4)
        .containerBackground(AppTheme.background, for: .widget)
    }

    private var systemLargeView: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("DEATHDATE", systemImage: "hourglass")
                    .font(.caption.weight(.semibold))
                    .tracking(2)
                    .foregroundStyle(AppTheme.accent)
                Spacer()
                Text(entry.snapshot.percentLivedFormatted + " lived")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(AppTheme.secondaryText)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.snapshot.totalDaysLeft.formatted())
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(AppTheme.primaryText)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                Text("DAYS REMAINING · \(entry.snapshot.yearsLeft) YEARS, \(entry.snapshot.daysInYearLeft) DAYS")
                    .font(.caption2.weight(.semibold))
                    .tracking(1.2)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            ProgressView(value: entry.snapshot.progressLived)
                .tint(AppTheme.accent)

            HStack {
                Text("\(entry.snapshot.weeksLived.formatted()) wks lived")
                Spacer()
                Text("\(entry.snapshot.weeksRemaining.formatted()) wks left")
            }
            .font(.caption2.monospacedDigit())
            .foregroundStyle(AppTheme.secondaryText)

            Divider().overlay(AppTheme.subtleBorder)

            VStack(alignment: .leading, spacing: 6) {
                Text("\"\(entry.quote.text)\"")
                    .font(.callout.italic())
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(4)

                Text("— \(entry.quote.author)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Spacer(minLength: 0)
        }
        .padding(6)
        .containerBackground(AppTheme.background, for: .widget)
    }
}

struct LifeCountdownWidget: Widget {
    let kind: String = "LifeCountdownWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeCountdownProvider()) { entry in
            LifeCountdownWidgetView(entry: entry)
        }
        .configurationDisplayName("Life Countdown")
        .description("See your estimated days remaining on your Lock Screen, Home Screen, or StandBy Mode.")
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
