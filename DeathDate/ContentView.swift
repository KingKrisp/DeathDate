import SwiftUI

enum DeadlineTab: Int, CaseIterable, Identifiable {
    case countdown
    case lifeWeeks
    case widgets
    case recalculate

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .countdown: return "Countdown"
        case .lifeWeeks: return "Life in Weeks"
        case .widgets: return "Widgets"
        case .recalculate: return "Recalculate"
        }
    }

    var systemImage: String {
        switch self {
        case .countdown: return "hourglass"
        case .lifeWeeks: return "square.grid.3x3.fill"
        case .widgets: return "square.grid.2x2"
        case .recalculate: return "clock.arrow.circlepath"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var store: LifeProfileStore
    @State private var selectedTab: DeadlineTab = .countdown
    @State private var isMenuPresented = false

    var body: some View {
        if !store.profile.hasCompletedOnboarding {
            OnboardingView(isRecalculating: false)
        } else {
            ZStack(alignment: .bottom) {
                AppTheme.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    DeadlineTopBar {
                        isMenuPresented = true
                    }

                    Group {
                        switch selectedTab {
                        case .countdown:
                            CountdownView()
                        case .lifeWeeks:
                            LifeGridView()
                        case .widgets:
                            WidgetsView()
                        case .recalculate:
                            RecalculateView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, 86)
                }

                DeadlineTabBar(selectedTab: $selectedTab)
            }
            .sheet(isPresented: $isMenuPresented) {
                DeadlineMenuView()
            }
        }
    }
}

struct DeadlineTabBar: View {
    @Binding var selectedTab: DeadlineTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DeadlineTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(.easeOut(duration: 0.16)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 18, weight: isSelected ? .semibold : .regular))
                            .frame(height: 20)

                        Text(tab.title)
                            .font(.system(size: 10.5, weight: isSelected ? .medium : .regular))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundStyle(isSelected ? AppTheme.primaryText : AppTheme.mutedText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(AppTheme.tabBarBackground)
                .shadow(color: Color.black.opacity(0.45), radius: 18, x: 0, y: 8)
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 18)
        .padding(.bottom, 8)
    }
}
