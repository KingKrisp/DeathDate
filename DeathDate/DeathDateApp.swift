import SwiftUI

@main
struct DeathDateApp: App {
    @StateObject private var store = LifeProfileStore.shared
    @StateObject private var notifications = NotificationManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(notifications)
                .preferredColorScheme(.dark)
        }
    }
}
