import SwiftUI

struct LifeGridView: View {
    @EnvironmentObject private var store: LifeProfileStore

    private let columnsPerRow = 52

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                let snap = store.profile.snapshot()
                let totalYears = max(Int(ceil(Double(snap.totalWeeks) / Double(columnsPerRow))), 1)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack(spacing: 12) {
                            statCard(title: "WEEKS LIVED", value: snap.weeksLived.formatted(), accent: false)
                            statCard(title: "WEEKS LEFT", value: snap.weeksRemaining.formatted(), accent: true)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Each dot represents one week of your estimated \(Int(snap.estimatedLifespanYears.rounded()))-year life (52 weeks per row).")
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)

                            Canvas { context, size in
                                let spacing: CGFloat = 2.0
                                let totalSpacing = spacing * CGFloat(columnsPerRow - 1)
                                let dotSize = max((size.width - totalSpacing) / CGFloat(columnsPerRow), 2.0)

                                for week in 0..<snap.totalWeeks {
                                    let row = week / columnsPerRow
                                    let col = week % columnsPerRow
                                    let x = CGFloat(col) * (dotSize + spacing)
                                    let y = CGFloat(row) * (dotSize + spacing)
                                    let rect = CGRect(x: x, y: y, width: dotSize, height: dotSize)
                                    let path = Path(ellipseIn: rect)

                                    if week < snap.weeksLived {
                                        context.fill(path, with: .color(AppTheme.primaryText.opacity(0.85)))
                                    } else if week == snap.weeksLived {
                                        context.fill(path, with: .color(AppTheme.accent))
                                    } else {
                                        context.fill(path, with: .color(Color.white.opacity(0.12)))
                                    }
                                }
                            }
                            .frame(height: CGFloat(totalYears) * 8.5)
                        }
                        .padding(16)
                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(AppTheme.subtleBorder, lineWidth: 1)
                        )
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Life in Weeks")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func statCard(title: String, value: String, accent: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2.weight(.semibold))
                .tracking(1.5)
                .foregroundStyle(AppTheme.secondaryText)
            Text(value)
                .font(.title2.bold().monospacedDigit())
                .foregroundStyle(accent ? AppTheme.accent : AppTheme.primaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.subtleBorder, lineWidth: 1)
        )
    }
}
