import Foundation
import UserNotifications

@MainActor
final class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    private let enabledKey = "deathdate.notifications.enabled"
    private let hourKey = "deathdate.notifications.hour"
    private let minuteKey = "deathdate.notifications.minute"
    private let frequencyKey = "deathdate.notifications.frequency"

    @Published var isEnabled: Bool {
        didSet {
            AppGroup.userDefaults.set(isEnabled, forKey: enabledKey)
            Task { await syncSchedule() }
        }
    }

    @Published var reminderTime: Date {
        didSet {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
            AppGroup.userDefaults.set(comps.hour ?? 9, forKey: hourKey)
            AppGroup.userDefaults.set(comps.minute ?? 0, forKey: minuteKey)
            Task { await syncSchedule() }
        }
    }

    @Published var dailyCount: Int {
        didSet {
            AppGroup.userDefaults.set(dailyCount, forKey: frequencyKey)
            Task { await syncSchedule() }
        }
    }

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private init() {
        let defaults = AppGroup.userDefaults
        self.isEnabled = defaults.bool(forKey: enabledKey)
        let hour = defaults.object(forKey: hourKey) as? Int ?? 9
        let minute = defaults.object(forKey: minuteKey) as? Int ?? 0
        self.reminderTime = Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
        let savedFreq = defaults.integer(forKey: frequencyKey)
        self.dailyCount = savedFreq == 0 ? 1 : savedFreq
        Task { await refreshAuthorizationStatus() }
    }

    func refreshAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        self.authorizationStatus = settings.authorizationStatus
    }

    func requestPermissionAndEnable() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            await refreshAuthorizationStatus()
            if granted {
                isEnabled = true
            } else {
                isEnabled = false
            }
        } catch {
            isEnabled = false
        }
    }

    func syncSchedule() async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        guard isEnabled else { return }

        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return
        }

        let baseComps = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let baseHour = baseComps.hour ?? 9
        let baseMinute = baseComps.minute ?? 0

        let offsets: [Int]
        switch dailyCount {
        case 2: offsets = [0, 8]
        case 3: offsets = [0, 5, 10]
        default: offsets = [0]
        }

        let snapshot = LifeProfileStore.shared.profile.snapshot()

        for (index, hourOffset) in offsets.enumerated() {
            let content = UNMutableNotificationContent()
            let quote = StoicQuotes.all[(index + Calendar.current.component(.day, from: Date())) % StoicQuotes.all.count]
            content.title = "\(snapshot.totalDaysLeft.formatted()) days left"
            content.body = "\"\(quote.text)\" — \(quote.author)"
            content.sound = .default

            var triggerComps = DateComponents()
            triggerComps.hour = (baseHour + hourOffset) % 24
            triggerComps.minute = baseMinute

            let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComps, repeats: true)
            let request = UNNotificationRequest(
                identifier: "deathdate.memento.\(index)",
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
    }

    func sendTestNotification() async {
        let center = UNUserNotificationCenter.current()
        let snapshot = LifeProfileStore.shared.profile.snapshot()
        let quote = StoicQuotes.quoteOfTheDay()

        let content = UNMutableNotificationContent()
        content.title = "Memento Mori · \(snapshot.totalDaysLeft.formatted()) days left"
        content.body = "\"\(quote.text)\" — \(quote.author)"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
        let request = UNNotificationRequest(identifier: "deathdate.test.\(UUID().uuidString)", content: content, trigger: trigger)
        try? await center.add(request)
    }
}
