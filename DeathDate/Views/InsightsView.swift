import SwiftUI

struct InsightsView: View {
    @State private var selectedQuote: StoicQuote = StoicQuotes.quoteOfTheDay()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        featuredCard(quote: selectedQuote)

                        Text("REFLECTIONS")
                            .font(.caption.weight(.semibold))
                            .tracking(2.5)
                            .foregroundStyle(AppTheme.secondaryText)
                            .padding(.top, 4)

                        LazyVStack(spacing: 12) {
                            ForEach(StoicQuotes.all) { quote in
                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedQuote = quote
                                    }
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("\"\(quote.text)\"")
                                            .font(.subheadline)
                                            .foregroundStyle(AppTheme.primaryText)
                                            .multilineTextAlignment(.leading)

                                        Text("— \(quote.author)")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.secondaryText)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(16)
                                    .background(
                                        selectedQuote.id == quote.id ? AppTheme.surfaceElevated : AppTheme.surface,
                                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(
                                                selectedQuote.id == quote.id ? AppTheme.accent.opacity(0.6) : AppTheme.subtleBorder,
                                                lineWidth: 1
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Philosophy Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if let random = StoicQuotes.all.randomElement() {
                            withAnimation { selectedQuote = random }
                        }
                    } label: {
                        Image(systemName: "shuffle")
                            .foregroundStyle(AppTheme.primaryText)
                    }
                }
            }
        }
    }

    private func featuredCard(quote: StoicQuote) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("DAILY REFLECTION")
                .font(.caption2.weight(.semibold))
                .tracking(2.5)
                .foregroundStyle(AppTheme.accent)

            Text("\"\(quote.text)\"")
                .font(.title3.weight(.medium))
                .foregroundStyle(AppTheme.primaryText)

            Text("— \(quote.author)")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)

            Divider().overlay(AppTheme.subtleBorder)

            VStack(alignment: .leading, spacing: 4) {
                Text("PROMPT")
                    .font(.caption2.weight(.semibold))
                    .tracking(2)
                    .foregroundStyle(AppTheme.secondaryText)
                Text(quote.prompt)
                    .font(.callout)
                    .foregroundStyle(AppTheme.primaryText.opacity(0.9))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AppTheme.subtleBorder, lineWidth: 1)
        )
    }
}
