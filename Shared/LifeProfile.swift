import Foundation
import WidgetKit

public enum AppGroup {
    public static let identifier = "group.com.kingkrisp.deathdate"

    public static var userDefaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}

public enum CountryRegion: String, Codable, CaseIterable, Identifiable {
    case canada = "Canada"
    case unitedStates = "United States"
    case unitedKingdom = "United Kingdom"
    case australia = "Australia"
    case japan = "Japan"
    case germany = "Germany"
    case france = "France"
    case italy = "Italy"
    case spain = "Spain"
    case switzerland = "Switzerland"
    case sweden = "Sweden"
    case netherlands = "Netherlands"
    case southKorea = "South Korea"
    case brazil = "Brazil"
    case mexico = "Mexico"
    case india = "India"
    case other = "Other / Global Average"

    public var id: String { rawValue }

    public var baselineLifespanYears: Double {
        switch self {
        case .canada: return 82.2
        case .unitedStates: return 78.4
        case .unitedKingdom: return 81.3
        case .australia: return 83.6
        case .japan: return 84.5
        case .germany: return 81.1
        case .france: return 83.0
        case .italy: return 83.5
        case .spain: return 83.6
        case .switzerland: return 84.0
        case .sweden: return 83.2
        case .netherlands: return 82.1
        case .southKorea: return 83.6
        case .brazil: return 76.0
        case .mexico: return 75.4
        case .india: return 71.2
        case .other: return 79.0
        }
    }
}

public enum BiologicalSex: String, Codable, CaseIterable, Identifiable {
    case male = "Male"
    case female = "Female"
    case preferNotToSay = "Prefer not to say"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .male: return -2.2
        case .female: return 2.2
        case .preferNotToSay: return 0.0
        }
    }
}

public enum SmokingHabit: String, Codable, CaseIterable, Identifiable {
    case never = "Never"
    case former = "Former smoker"
    case occasional = "Occasionally"
    case daily = "Daily"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .never: return 1.5
        case .former: return -1.2
        case .occasional: return -4.5
        case .daily: return -9.5
        }
    }
}

public enum ExerciseLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary = "Rarely or never"
    case light = "1–2 times a week"
    case moderate = "3–4 times a week"
    case active = "5+ times a week"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .sedentary: return -3.2
        case .light: return 0.0
        case .moderate: return 2.5
        case .active: return 4.0
        }
    }
}

public enum SleepQuality: String, Codable, CaseIterable, Identifiable {
    case underSix = "Less than 6 hours"
    case sixToSeven = "6–7 hours"
    case sevenToEight = "7–8 hours"
    case overEight = "More than 8 hours"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .underSix: return -2.5
        case .sixToSeven: return 0.0
        case .sevenToEight: return 1.8
        case .overEight: return 0.4
        }
    }
}

public enum DietQuality: String, Codable, CaseIterable, Identifiable {
    case poor = "Mostly processed"
    case average = "Balanced"
    case healthy = "Mostly whole foods"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .poor: return -2.8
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
        case .low: return 1.2
        case .moderate: return 0.0
        case .high: return -2.5
        }
    }
}

public enum AlcoholIntake: String, Codable, CaseIterable, Identifiable {
    case none = "Never"
    case light = "Occasionally"
    case moderate = "A few times a week"
    case heavy = "Daily"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .none: return 1.0
        case .light: return 0.0
        case .moderate: return -1.8
        case .heavy: return -5.5
        }
    }
}

/// High-impact actuarial predictor #1: Body Mass Index category.
public enum BodyMassCategory: String, Codable, CaseIterable, Identifiable {
    case underweight = "Underweight (BMI < 18.5)"
    case healthy = "Healthy weight (BMI 18.5–24.9)"
    case overweight = "Overweight (BMI 25–29.9)"
    case obese = "Obese (BMI 30–34.9)"
    case severelyObese = "Severe obesity (BMI 35+)"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .underweight: return -1.5
        case .healthy: return 1.5
        case .overweight: return -0.6
        case .obese: return -3.2
        case .severelyObese: return -6.5
        }
    }
}

/// High-impact actuarial predictor #2: Blood pressure & cardiometabolic health.
public enum CardiometabolicHealth: String, Codable, CaseIterable, Identifiable {
    case optimal = "Normal BP & no chronic conditions"
    case managed = "Managed high BP or cholesterol"
    case unmanaged = "Unmanaged high BP or diabetes"
    case multiple = "Multiple chronic conditions"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .optimal: return 1.5
        case .managed: return -1.5
        case .unmanaged: return -5.5
        case .multiple: return -8.5
        }
    }
}

/// High-impact actuarial predictor #3: Family longevity & hereditary risk.
public enum FamilyLongevity: String, Codable, CaseIterable, Identifiable {
    case longLived = "Strong longevity (85+ in family)"
    case average = "Average family lifespan"
    case earlyRisk = "Early heart disease or cancer (< 60)"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .longLived: return 3.2
        case .average: return 0.0
        case .earlyRisk: return -3.8
        }
    }
}

/// High-impact epidemiological predictor #4: Social connection & support.
public enum SocialConnection: String, Codable, CaseIterable, Identifiable {
    case strong = "Strong close circle"
    case moderate = "Moderate social life"
    case isolated = "Mostly isolated or lonely"

    public var id: String { rawValue }

    public var yearAdjustment: Double {
        switch self {
        case .strong: return 2.0
        case .moderate: return 0.0
        case .isolated: return -3.5
        }
    }
}

public struct LifeProfile: Codable, Equatable {
    public var birthDate: Date
    public var country: CountryRegion
    public var biologicalSex: BiologicalSex
    public var useCustomLifespan: Bool
    public var customLifespanYears: Double
    public var smoking: SmokingHabit
    public var exercise: ExerciseLevel
    public var sleep: SleepQuality
    public var diet: DietQuality
    public var stress: StressLevel
    public var alcohol: AlcoholIntake
    public var bodyMass: BodyMassCategory
    public var cardiometabolic: CardiometabolicHealth
    public var familyLongevity: FamilyLongevity
    public var socialConnection: SocialConnection
    public var hasCompletedOnboarding: Bool

    public init(
        birthDate: Date = Calendar.current.date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? Date(),
        country: CountryRegion = .canada,
        biologicalSex: BiologicalSex = .preferNotToSay,
        useCustomLifespan: Bool = false,
        customLifespanYears: Double = 80.0,
        smoking: SmokingHabit = .never,
        exercise: ExerciseLevel = .moderate,
        sleep: SleepQuality = .sevenToEight,
        diet: DietQuality = .average,
        stress: StressLevel = .moderate,
        alcohol: AlcoholIntake = .light,
        bodyMass: BodyMassCategory = .healthy,
        cardiometabolic: CardiometabolicHealth = .optimal,
        familyLongevity: FamilyLongevity = .average,
        socialConnection: SocialConnection = .moderate,
        hasCompletedOnboarding: Bool = false
    ) {
        self.birthDate = birthDate
        self.country = country
        self.biologicalSex = biologicalSex
        self.useCustomLifespan = useCustomLifespan
        self.customLifespanYears = customLifespanYears
        self.smoking = smoking
        self.exercise = exercise
        self.sleep = sleep
        self.diet = diet
        self.stress = stress
        self.alcohol = alcohol
        self.bodyMass = bodyMass
        self.cardiometabolic = cardiometabolic
        self.familyLongevity = familyLongevity
        self.socialConnection = socialConnection
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.birthDate = try container.decodeIfPresent(Date.self, forKey: .birthDate)
            ?? Calendar.current.date(from: DateComponents(year: 2000, month: 1, day: 1))
            ?? Date()
        self.country = try container.decodeIfPresent(CountryRegion.self, forKey: .country) ?? .canada
        self.biologicalSex = try container.decodeIfPresent(BiologicalSex.self, forKey: .biologicalSex) ?? .preferNotToSay
        self.useCustomLifespan = try container.decodeIfPresent(Bool.self, forKey: .useCustomLifespan) ?? false
        self.customLifespanYears = try container.decodeIfPresent(Double.self, forKey: .customLifespanYears) ?? 80.0
        self.smoking = try container.decodeIfPresent(SmokingHabit.self, forKey: .smoking) ?? .never
        self.exercise = try container.decodeIfPresent(ExerciseLevel.self, forKey: .exercise) ?? .moderate
        self.sleep = try container.decodeIfPresent(SleepQuality.self, forKey: .sleep) ?? .sevenToEight
        self.diet = try container.decodeIfPresent(DietQuality.self, forKey: .diet) ?? .average
        self.stress = try container.decodeIfPresent(StressLevel.self, forKey: .stress) ?? .moderate
        self.alcohol = try container.decodeIfPresent(AlcoholIntake.self, forKey: .alcohol) ?? .light
        self.bodyMass = try container.decodeIfPresent(BodyMassCategory.self, forKey: .bodyMass) ?? .healthy
        self.cardiometabolic = try container.decodeIfPresent(CardiometabolicHealth.self, forKey: .cardiometabolic) ?? .optimal
        self.familyLongevity = try container.decodeIfPresent(FamilyLongevity.self, forKey: .familyLongevity) ?? .average
        self.socialConnection = try container.decodeIfPresent(SocialConnection.self, forKey: .socialConnection) ?? .moderate
        self.hasCompletedOnboarding = try container.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? false
    }

    /// Actuarial estimate combining country & sex baseline, conditional survival boost for age already lived,
    /// lifestyle + biometric + hereditary + social factors, and compounding cardiovascular risk interaction.
    public func estimatedLifespanYears(at now: Date = Date()) -> Double {
        if useCustomLifespan {
            return min(max(customLifespanYears, 1.0), 120.0)
        }

        let currentAge = max(now.timeIntervalSince(birthDate) / (365.2425 * 86_400.0), 0.0)

        // Conditional survival adjustment: surviving past midlife raises remaining expected total lifespan
        let survivalBoost: Double
        if currentAge <= 35 {
            survivalBoost = 0.0
        } else if currentAge <= 65 {
            survivalBoost = (currentAge - 35.0) * 0.07
        } else {
            survivalBoost = 2.1 + (currentAge - 65.0) * 0.22
        }

        let rawDelta = biologicalSex.yearAdjustment
            + smoking.yearAdjustment
            + exercise.yearAdjustment
            + sleep.yearAdjustment
            + diet.yearAdjustment
            + stress.yearAdjustment
            + alcohol.yearAdjustment
            + bodyMass.yearAdjustment
            + cardiometabolic.yearAdjustment
            + familyLongevity.yearAdjustment
            + socialConnection.yearAdjustment

        // Diminishing returns on stacked positive adjustments so estimates stay epidemiologically realistic
        let dampenedDelta: Double
        if rawDelta > 0 {
            dampenedDelta = 14.0 * tanh(rawDelta / 16.0)
        } else {
            dampenedDelta = rawDelta
        }

        // Compounding penalty when daily smoking co-occurs with unmanaged hypertension/diabetes or multiple conditions
        let interactionPenalty: Double
        if smoking == .daily && (cardiometabolic == .unmanaged || cardiometabolic == .multiple) {
            interactionPenalty = -2.5
        } else {
            interactionPenalty = 0.0
        }

        let estimated = country.baselineLifespanYears + survivalBoost + dampenedDelta + interactionPenalty
        let minimumFloor = max(45.0, currentAge + 2.0)
        return min(max(estimated.rounded(), minimumFloor), 108.0)
    }

    public var estimatedLifespanYears: Double {
        estimatedLifespanYears(at: Date())
    }

    public var estimatedLifespanWholeYears: Int {
        Int(estimatedLifespanYears.rounded())
    }

    public var targetDate: Date {
        let totalSeconds = estimatedLifespanYears * 365.2425 * 86_400.0
        return birthDate.addingTimeInterval(totalSeconds)
    }

    public func snapshot(at now: Date = Date()) -> LifeCountdownSnapshot {
        let lifespan = estimatedLifespanYears(at: now)
        let target = birthDate.addingTimeInterval(lifespan * 365.2425 * 86_400.0)
        let totalDuration = max(target.timeIntervalSince(birthDate), 1.0)
        let elapsed = max(now.timeIntervalSince(birthDate), 0.0)
        let remaining = max(target.timeIntervalSince(now), 0.0)

        let totalDaysRemaining = Int(remaining / 86_400.0)
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .day, .hour, .minute, .second], from: now, to: target)

        let progress = min(max(elapsed / totalDuration, 0.0), 1.0)
        let totalWeeks = max(Int(lifespan.rounded()) * 52, 52)
        let weeksLived = min(max(Int(elapsed / (7.0 * 86_400.0)), 0), totalWeeks)

        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: now) ?? 1
        let yearRange = calendar.range(of: .day, in: .year, for: now)
        let totalDaysInYear = yearRange?.count ?? 365

        return LifeCountdownSnapshot(
            now: now,
            birthDate: birthDate,
            targetDate: target,
            estimatedLifespanYears: lifespan,
            totalDaysLeft: totalDaysRemaining,
            yearsLeft: max(components.year ?? 0, 0),
            daysInYearLeft: max(components.day ?? 0, 0),
            hoursLeft: max(components.hour ?? 0, 0),
            minutesLeft: max(components.minute ?? 0, 0),
            secondsLeft: max(components.second ?? 0, 0),
            progressLived: progress,
            weeksLived: weeksLived,
            totalWeeks: totalWeeks,
            dayOfYear: dayOfYear,
            totalDaysInYear: totalDaysInYear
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
    public let dayOfYear: Int
    public let totalDaysInYear: Int

    public var estimatedLifespanWholeYears: Int {
        Int(estimatedLifespanYears.rounded())
    }

    public var weeksRemaining: Int {
        max(totalWeeks - weeksLived, 0)
    }

    public var daysLeftInYear: Int {
        max(totalDaysInYear - dayOfYear, 0)
    }

    public var yearProgress: Double {
        min(max(Double(dayOfYear) / Double(max(totalDaysInYear, 1)), 0.0), 1.0)
    }

    public var yearPercentFormatted: String {
        "\(Int((yearProgress * 100.0).rounded()))%"
    }

    public var percentLivedOneDecimal: String {
        String(format: "%.1f%%", progressLived * 100.0)
    }

    public var percentLivedFormatted: String {
        String(format: "%.2f%%", progressLived * 100.0)
    }
}

public final class LifeProfileStore: ObservableObject {
    public static let shared = LifeProfileStore()
    private static let storageKey = "deathdate.lifeProfile.v2"
    private static let legacyStorageKey = "deathdate.lifeProfile.v1"

    @Published public var profile: LifeProfile {
        didSet {
            save(profile)
        }
    }

    private init() {
        self.profile = Self.load()
    }

    public static func load() -> LifeProfile {
        if let data = AppGroup.userDefaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(LifeProfile.self, from: data) {
            return decoded
        }
        if let legacyData = AppGroup.userDefaults.data(forKey: legacyStorageKey),
           let decoded = try? JSONDecoder().decode(LifeProfile.self, from: legacyData) {
            return decoded
        }
        return LifeProfile()
    }

    public func save(_ profile: LifeProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            AppGroup.userDefaults.set(data, forKey: Self.storageKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
