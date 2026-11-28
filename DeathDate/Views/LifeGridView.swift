import SwiftUI

struct LifeGridView: View {
    @EnvironmentObject private var store: LifeProfileStore

    private let columns = 52

    var body: some View {
        let snap = store.profile.snapshot()
        let totalRows = max(Int(ceil(Double(snap.totalWeeks) / Double(columns))), 1)

        VStack(alignment: .leading, spacing: 10) {
            Text("Your life in weeks")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .padding(.top, 4)

            Text("Each square is one week of your estimated life.")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)

            HStack(spacing: 18) {
                legendItem(color: AppTheme.primaryText, label: "Lived")
                legendItem(color: AppTheme.unlivedSquare, label: "Remaining")
            }

            Text("You've lived \(snap.weeksLived.formatted()) of \(snap.totalWeeks.formatted()) weeks (\(snap.percentLivedOneDecimal) of your predicted life).")
                .font(.system(size: 13.5, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 4)

            GeometryReader { geo in
                let gap: CGFloat = 1.4
                let maxCellByWidth = (geo.size.width - gap * CGFloat(columns - 1)) / CGFloat(columns)
                let maxCellByHeight = (geo.size.height - gap * CGFloat(totalRows - 1)) / CGFloat(totalRows)
                let cellSize = max(min(maxCellByWidth, maxCellByHeight), 1.5)

                let gridWidth = CGFloat(columns) * cellSize + CGFloat(columns - 1) * gap
                let gridHeight = CGFloat(totalRows) * cellSize + CGFloat(totalRows - 1) * gap
                let originX = max((geo.size.width - gridWidth) / 2.0, 0)
                let originY = max((geo.size.height - gridHeight) / 2.0, 0)

                Canvas { context, _ in
                    let corner = max(cellSize * 0.16, 0.6)
                    for index in 0..<snap.totalWeeks {
                        let row = index / columns
                        let col = index % columns
                        let x = originX + CGFloat(col) * (cellSize + gap)
                        let y = originY + CGFloat(row) * (cellSize + gap)
                        let rect = CGRect(x: x, y: y, width: cellSize, height: cellSize)
                        let path = Path(roundedRect: rect, cornerRadius: corner)
                        let color = index < snap.weeksLived ? AppTheme.primaryText : AppTheme.unlivedSquare
                        context.fill(path, with: .color(color))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                .fill(color)
                .frame(width: 14, height: 7)

            Text(label)
                .font(.system(size: 12.5, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)
        }
    }
}
