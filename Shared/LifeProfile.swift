import Foundation
import WidgetKit

public enum AppGroup {
    public static let identifier = "group.com.kingkrisp.deathdate"

    public static var userDefaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}

public enum SmokingHabit: String, Codable, CaseIterable, Identifiable {
    case never = "Never"
    case former = "Former"
    case occasional = "Occasional"
    case daily = "Daily"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .never: return 1.5
        case .former: return -1.0
        case .occasional: return -4.0
        case .daily: return -8.0
        }
    }
}

public enum ExerciseLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary = "Sedentary"
    case light = "1–2x / week"
    case moderate = "3–4x / week"
    case active = "5+ / week"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .sedentary: return -3.0
        case .light: return 0.0
        case .moderate: return 2.5
        case .active: return 4.0
        }
    }
}

public enum SleepQuality: String, Codable, CaseIterable, Identifiable {
    case underSix = "< 6 hours"
    case sixToSeven = "6–7 hours"
    case sevenToEight = "7–8 hours"
    case overEight = "8+ hours"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .underSix: return -2.5
        case .sixToSeven: return 0.0
        case .sevenToEight: return 2.0
        case .overEight: return 0.5
        }
    }
}

public enum DietQuality: String, Codable, CaseIterable, Identifiable {
    case poor = "Mostly Processed"
    case average = "Balanced"
    case healthy = "Whole Foods"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .poor: return -2.5
        case .average: return 0.0
        case .healthy: return 2.5
        }
    }
}

public enum StressLevel: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case moderate = "Moderate"
    case high = "High"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .low: return 1.5
        case .moderate: return 0.0
        case .high: return -2.5
        }
    }
}

public enum AlcoholIntake: String, Codable, CaseIterable, Identifiable {
    case none = "None"
    case light = "Light"
    case moderate = "Moderate"
    case heavy = "Heavy"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .none: return 1.0
        case .light: return 0.0
        case .moderate: return -1.5
        case .heavy: return -5.0
        }
    }
}

public struct LifeProfile: Codable, Equatable {
    public var birthDate: Date
    public var useCustomLifespan: Bool
    public var customLifespanYears: Double
    public var smoking: SmokingHabit
    public var exercise: ExerciseLevel
    public var sleep: SleepQuality
    public var diet: DietQuality
    public var stress: StressLevel
    public var alcohol: AlcoholIntake
    public var hasCompletedOnboarding: Bool

    public static let baseLifespanYears: Double = 79.0

    public init(
        birthDate: Date = Calendar.current.date(byAdding: .year, value: -28, to: Date()) ?? Date(),
        useCustomLifespan: Bool = false,
        customLifespanYears: Double = 82.0,
        smoking: SmokingHabit = .never,
        exercise: ExerciseLevel = .moderate,
        sleep: SleepQuality = .sevenToEight,
        diet: DietQuality = .average,
        stress: StressLevel = .moderate,
        alcohol: AlcoholIntake = .light,
        hasCompletedOnboarding: Bool = false
    ) {
        self.birthDate = birthDate
        self.useCustomLifespan = useCustomLifespan
        self.customLifespanYears = customLifespanYears
        self.smoking = smoking
        self.exercise = exercise
        self.sleep = sleep
        self.diet = diet
        self.stress = stress
        self.alcohol = alcohol
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }

    public var estimatedLifespanYears: Double {
        if useCustomLifespan {
            return min(max(customLifespanYears, 1.0), 120.0)
        }
        let adjusted = Self.baseLifespanYears
            + smoking.yearAdjustment
            + exercise.yearAdjustment
            + sleep.yearAdjustment
            + diet.yearAdjustment
            + stress.yearAdjustment
            + alcohol.yearAdjustment
        return min(max(adjusted, 45.0), 105.0)
    }

    public var targetDate: Date {
        let totalSeconds = estimatedLifespanYears * 365.2425 * 86_400.0
        return birthDate.addingTimeInterval(totalSeconds)
    }

    public func snapshot(at now: Date = Date()) -> LifeCountdownSnapshot {
        let target = targetDate
        let totalDuration = max(target.timeIntervalSince(birthDate), 1.0)
        let elapsed = max(now.timeIntervalSince(birthDate), 0.0)
        let remaining = max(target.timeIntervalSince(now), 0.0)

        let totalDaysRemaining = Int(remaining / 86_400.0)
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .day, .hour, .minute, .second], from: now, to: target)

        let progress = min(max(elapsed / totalDuration, 0.0), 1.0)
        let totalWeeks = max(Int(estimatedLifespanYears * 52.1775), 1)
        let weeksLived = min(Int(elapsed / (7.0 * 86_400.0)), totalWeeks)

        return LifeCountdownSnapshot(
            now: now,
            birthDate: birthDate,
            targetDate: target,
            estimatedLifespanYears: estimatedLifespanYears,
            totalDaysLeft: totalDaysRemaining,
            yearsLeft: max(components.year ?? 0, 0),
            daysInYearLeft: max(components.day ?? 0, 0),
            hoursLeft: max(components.hour ?? 0, 0),
            minutesLeft: max(components.minute ?? 0, 0),
            secondsLeft: max(components.second ?? 0, 0),
            progressLived: progress,
            weeksLived: weeksLived,
            totalWeeks: totalWeeks
        )
    }
}

public struct LifeCountdownSnapshot: Equatable {
    public let now: Date
    public let birthDate: Date
    public let targetDate: Date
    public let estimatedLifespanYears: Double
    public let totalDaysLeft: Int
    public let yearsLeft: Int
    public let daysInYearLeft: Int
    public let hoursLeft: Int
    public let minutesLeft: Int
    public let secondsLeft: Int
    public let progressLived: Double
    public let weeksLived: Int
    public let totalWeeks: Int

    public var weeksRemaining: Int {
        max(totalWeeks - weeksLived, 0)
    }

    public var percentLivedFormatted: String {
        String(format: "%.2f%%", progressLived * 100.0)
    }

    public var percentLivedPreciseFormatted: String {
        String(format: "%.5f%%", progressLived * 100.0)
    }
}

public final class LifeProfileStore: ObservableObject {
    public static let shared = LifeProfileStore()
    private static let storageKey = "deathdate.lifeProfile.v1"

    @Published public var profile: LifeProfile {
        didSet {
            save(profile)
        }
    }

    private init() {
        self.profile = Self.load()
    }

    public static func load() -> LifeProfile {
        guard let data = AppGroup.userDefaults.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(LifeProfile.self, from: data) else {
            return LifeProfile()
        }
        return decoded
    }

    public func save(_ profile: LifeProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            AppGroup.userDefaults.set(data, forKey: Self.storageKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
