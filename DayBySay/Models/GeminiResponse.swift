import Foundation

// MARK: - Extracted Learning Deck (Structured Output)

public struct ExtractionResult: Codable, Equatable {
    public let scenarioCategory: String
    public let scenarioSummary: String
    public let suggestedPoliteReply: String
    public let suggestedPoliteReplyTranslation: String
    public let vocabularyItems: [ExtractedVocabularyItem]
}

public struct ExtractedVocabularyItem: Codable, Identifiable, Equatable {
    public var id: String { term }
    public let term: String
    public let phoneticIpa: String
    public let partOfSpeech: String
    public let translatedMeaning: String
    public let contextSentence: String
    public let culturalExplanation: String

    private enum CodingKeys: String, CodingKey {
        case term
        case englishTerm
        case phoneticIpa
        case partOfSpeech
        case translatedMeaning
        case contextSentence
        case culturalExplanation
    }

    public init(
        term: String,
        phoneticIpa: String,
        partOfSpeech: String,
        translatedMeaning: String,
        contextSentence: String,
        culturalExplanation: String
    ) {
        self.term = term
        self.phoneticIpa = phoneticIpa
        self.partOfSpeech = partOfSpeech
        self.translatedMeaning = translatedMeaning
        self.contextSentence = contextSentence
        self.culturalExplanation = culturalExplanation
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let decodedTerm = try container.decodeIfPresent(String.self, forKey: .term), !decodedTerm.isEmpty {
            self.term = decodedTerm
        } else {
            self.term = try container.decode(String.self, forKey: .englishTerm)
        }
        self.phoneticIpa = try container.decodeIfPresent(String.self, forKey: .phoneticIpa) ?? ""
        self.partOfSpeech = try container.decodeIfPresent(String.self, forKey: .partOfSpeech) ?? "phrase"
        self.translatedMeaning = try container.decode(String.self, forKey: .translatedMeaning)
        self.contextSentence = try container.decodeIfPresent(String.self, forKey: .contextSentence) ?? ""
        self.culturalExplanation = try container.decodeIfPresent(String.self, forKey: .culturalExplanation) ?? ""
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(term, forKey: .term)
        try container.encode(phoneticIpa, forKey: .phoneticIpa)
        try container.encode(partOfSpeech, forKey: .partOfSpeech)
        try container.encode(translatedMeaning, forKey: .translatedMeaning)
        try container.encode(contextSentence, forKey: .contextSentence)
        try container.encode(culturalExplanation, forKey: .culturalExplanation)
    }
}

// MARK: - Gemini REST API Wire Models

struct GeminiRequest: Encodable {
    let contents: [GeminiContent]
    let generationConfig: GeminiGenerationConfig
}

struct GeminiContent: Encodable {
    let parts: [GeminiPart]
}

struct GeminiPart: Encodable {
    let text: String
}

struct GeminiGenerationConfig: Encodable {
    let responseMimeType: String
    let temperature: Double
}

struct GeminiAPIResponse: Decodable {
    let candidates: [GeminiCandidate]?
    let error: GeminiError?
}

struct GeminiCandidate: Decodable {
    let content: GeminiResponseContent?
}

struct GeminiResponseContent: Decodable {
    let parts: [GeminiResponsePart]?
}

struct GeminiResponsePart: Decodable {
    let text: String?
}

struct GeminiError: Decodable {
    let code: Int?
    let message: String?
    let status: String?
}
