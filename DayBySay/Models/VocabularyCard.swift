import Foundation
import SwiftData

@Model
public final class VocabularyCard: Identifiable {
    @Attribute(.unique) public var id: UUID
    /// Stored term in the language being learned (property name kept for SwiftData migration safety).
    public var englishTerm: String
    public var phoneticIpa: String
    public var partOfSpeech: String
    /// Language code of the language being learned (defaults to "en" for legacy migrated cards).
    public var learningLanguageCode: String = "en"
    /// Language code of the user's native language used for `translatedMeaning` and `culturalExplanation`.
    public var targetLanguageCode: String
    public var translatedMeaning: String
    public var contextSentence: String
    public var culturalExplanation: String

    // Spaced Repetition Parameters (SuperMemo-2)
    public var repetitionCount: Int
    public var intervalDays: Int
    public var easeFactor: Double
    public var lastReviewedAt: Date?
    public var nextDueAt: Date
    public var isMastered: Bool

    public var session: ConversationSession?

    /// Convenience accessor for the term in the learning language.
    public var term: String {
        get { englishTerm }
        set { englishTerm = newValue }
    }

    /// Resolved target language being learned for this card.
    public var learningLanguage: AppLanguage {
        AppLanguage.from(code: learningLanguageCode, fallback: .english)
    }

    /// Resolved native language used for this card's definition and tips.
    public var nativeLanguage: AppLanguage {
        AppLanguage.from(code: targetLanguageCode, fallback: .english)
    }

    public init(
        term: String,
        phoneticIpa: String,
        partOfSpeech: String,
        learningLanguageCode: String,
        nativeLanguageCode: String,
        translatedMeaning: String,
        contextSentence: String,
        culturalExplanation: String
    ) {
        self.id = UUID()
        self.englishTerm = term
        self.phoneticIpa = phoneticIpa
        self.partOfSpeech = partOfSpeech
        self.learningLanguageCode = learningLanguageCode
        self.targetLanguageCode = nativeLanguageCode
        self.translatedMeaning = translatedMeaning
        self.contextSentence = contextSentence
        self.culturalExplanation = culturalExplanation
        self.repetitionCount = 0
        self.intervalDays = 1
        self.easeFactor = 2.5
        self.lastReviewedAt = nil
        self.nextDueAt = Date()
        self.isMastered = false
    }
}
