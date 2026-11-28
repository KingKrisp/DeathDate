import Foundation

public struct StoicQuote: Identifiable, Hashable {
    public let id: Int
    public let text: String
    public let author: String
    public let prompt: String
}

public enum StoicQuotes {
    public static let all: [StoicQuote] = [
        StoicQuote(
            id: 1,
            text: "You could leave life right now. Let that determine what you do and say and think.",
            author: "Marcus Aurelius",
            prompt: "What is one thing you are putting off that actually matters today?"
        ),
        StoicQuote(
            id: 2,
            text: "It is not that we have a short time to live, but that we waste a lot of it.",
            author: "Seneca",
            prompt: "Where did your attention go in the last 24 hours?"
        ),
        StoicQuote(
            id: 3,
            text: "How long are you going to wait before you demand the best for yourself?",
            author: "Epictetus",
            prompt: "Name one standard you can raise right now."
        ),
        StoicQuote(
            id: 4,
            text: "Think of yourself as dead. You have lived your life. Now, take what's left and live it properly.",
            author: "Marcus Aurelius",
            prompt: "If today were a bonus day, how would you spend the next hour?"
        ),
        StoicQuote(
            id: 5,
            text: "Begin at once to live, and count each separate day as a separate life.",
            author: "Seneca",
            prompt: "What would make today feel complete by tonight?"
        ),
        StoicQuote(
            id: 6,
            text: "Let us prepare our minds as if we'd come to the very end of life. Let us postpone nothing.",
            author: "Seneca",
            prompt: "Who deserves a message or call from you today?"
        ),
        StoicQuote(
            id: 7,
            text: "Waste no more time arguing about what a good person should be. Be one.",
            author: "Marcus Aurelius",
            prompt: "What small action aligns with who you want to be?"
        ),
        StoicQuote(
            id: 8,
            text: "No person has the power to have everything they want, but it is in their power not to want what they don't have.",
            author: "Seneca",
            prompt: "What can you appreciate right now without adding anything new?"
        ),
        StoicQuote(
            id: 9,
            text: "Keep death and exile before your eyes each day, and you will never entertain any abject thought.",
            author: "Epictetus",
            prompt: "Which worry today will not matter a year from now?"
        ),
        StoicQuote(
            id: 10,
            text: "Life is long if you know how to use it.",
            author: "Seneca",
            prompt: "What activity makes you feel most alive and present?"
        ),
        StoicQuote(
            id: 11,
            text: "When you arise in the morning, think of what a precious privilege it is to be alive—to breathe, to think, to enjoy, to love.",
            author: "Marcus Aurelius",
            prompt: "Pause for three breaths and notice something ordinary you're grateful for."
        ),
        StoicQuote(
            id: 12,
            text: "We are dying every day; for every day a little of our life is taken from us.",
            author: "Seneca",
            prompt: "Trade one distraction today for something meaningful."
        ),
        StoicQuote(
            id: 13,
            text: "Don't explain your philosophy. Embody it.",
            author: "Epictetus",
            prompt: "What principle will guide your next decision?"
        ),
        StoicQuote(
            id: 14,
            text: "The whole future lies in uncertainty: live immediately.",
            author: "Seneca",
            prompt: "What have you been saving for 'someday'?"
        ),
        StoicQuote(
            id: 15,
            text: "Dwell on the beauty of life. Watch the stars, and see yourself running with them.",
            author: "Marcus Aurelius",
            prompt: "Step outside and look at the sky for two minutes today."
        ),
        StoicQuote(
            id: 16,
            text: "He who fears death will never do anything worthy of a living person.",
            author: "Seneca",
            prompt: "What bold step would you take if you weren't afraid of failing?"
        ),
        StoicQuote(
            id: 17,
            text: "The happiness of your life depends upon the quality of your thoughts.",
            author: "Marcus Aurelius",
            prompt: "Which unhelpful thought can you let go of right now?"
        ),
        StoicQuote(
            id: 18,
            text: "While we wait for life, life passes.",
            author: "Seneca",
            prompt: "What are you waiting for permission to start?"
        )
    ]

    public static func quoteOfTheDay(for date: Date = Date()) -> StoicQuote {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        let index = abs(dayOfYear - 1) % all.count
        return all[index]
    }
}
