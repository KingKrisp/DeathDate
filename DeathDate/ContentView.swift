import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: LifeProfileStore

    var body: some View {
        if !store.profile.hasCompletedOnboarding {
            OnboardingView()
        } else {
            TabView {
                CountdownView()
                    .tabItem {
                        Label("Countdown", systemImage: "hourglass")
                    }

                LifeGridView()
                    .tabItem {
                        Label("Life Grid", systemImage: "circle.grid.3x3.fill")
                    }

                InsightsView()
                    .tabItem {
                        Label("Insights", systemImage: "quote.opening")
                    }

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "slider.horizontal.3")
                    }
            }
            .tint(AppTheme.accent)
        }
    }
}
