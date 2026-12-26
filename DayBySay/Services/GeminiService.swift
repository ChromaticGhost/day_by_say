import Foundation

/// Service for interacting with Google Gemini to extract structured learning decks
/// from real-world transcripts in any supported learning language.
@MainActor
public final class GeminiService: ObservableObject {
    @Published public var isAnalyzing: Bool = false
    @Published public var errorMessage: String? = nil

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    /// Analyzes a raw transcript in `learningLanguage` and returns structured vocabulary
    /// and polite replies explained in `nativeLanguage`.
    public func extractLearningDeck(
        from transcript: String,
        learningLanguage: AppLanguage,
        nativeLanguage: AppLanguage
    ) async throws -> ExtractionResult {
        guard !transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw NSError(domain: "DayBySay", code: 400, userInfo: [NSLocalizedDescriptionKey: "Transcript is empty"])
        }

        isAnalyzing = true
        errorMessage = nil
        defer { isAnalyzing = false }

        let apiKey = APIConfig.geminiAPIKey
        let activeModels = ["gemini-3.6-flash", "gemini-3.5-flash-lite"]

        let prompt = """
        You are DayBySay, an empathetic AI language coach helping learners master practical, everyday spoken \(learningLanguage.englishName) (\(learningLanguage.displayName)).

        Analyze the following real-life spoken \(learningLanguage.englishName) conversation transcript:
        \"\"\"
        \(transcript)
        \"\"\"

        Target Language Being Learned: \(learningLanguage.englishName) (\(learningLanguage.displayName))
        Learner's Native Language (for all translations, summaries, definitions, and cultural tips): \(nativeLanguage.englishName) (\(nativeLanguage.displayName))

        Extract:
        1. "scenarioCategory": One of ["Grocery", "Clinic/Pharmacy", "Public Transit", "Banking", "Dining/Cafe", "Neighborhood/Small Talk", "Daily Life"].
        2. "scenarioSummary": 1 concise sentence in \(nativeLanguage.displayName) explaining what took place.
        3. "suggestedPoliteReply": A natural, polite phrase (1-2 sentences in clear \(learningLanguage.englishName)) the learner can say back in this situation next time.
        4. "suggestedPoliteReplyTranslation": Translation of the suggested reply in \(nativeLanguage.displayName).
        5. "vocabularyItems": Exactly 2 to 4 high-yield, high-frequency survival words, idioms, or phrases from the conversation in \(learningLanguage.englishName). For each item:
           - "term": Word or short phrase in \(learningLanguage.englishName).
           - "phoneticIpa": \(learningLanguage.pronunciationPromptHint).
           - "partOfSpeech": "noun", "verb", "phrase", "adjective", etc.
           - "translatedMeaning": Clear definition in \(nativeLanguage.displayName).
           - "contextSentence": The real sentence (or natural variation) in \(learningLanguage.englishName) from the conversation using the term.
           - "culturalExplanation": A 1-sentence cultural or practical tip in \(nativeLanguage.displayName) explaining how and why this term is used in everyday \(learningLanguage.englishName) conversation.

        Return ONLY valid JSON matching this schema:
        {
          "scenarioCategory": "string",
          "scenarioSummary": "string",
          "suggestedPoliteReply": "string",
          "suggestedPoliteReplyTranslation": "string",
          "vocabularyItems": [
            {
              "term": "string",
              "phoneticIpa": "string",
              "partOfSpeech": "string",
              "translatedMeaning": "string",
              "contextSentence": "string",
              "culturalExplanation": "string"
            }
          ]
        }
        """

        let requestBody = GeminiRequest(
            contents: [
                GeminiContent(parts: [GeminiPart(text: prompt)])
            ],
            generationConfig: GeminiGenerationConfig(
                responseMimeType: "application/json",
                temperature: 0.2
            )
        )

        guard let encodedBody = try? JSONEncoder().encode(requestBody) else {
            return generateResilientFallbackDeck(
                for: transcript,
                learningLanguage: learningLanguage,
                nativeLanguage: nativeLanguage
            )
        }

        for model in activeModels {
            let endpointString = "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent?key=\(apiKey)"
            guard let url = URL(string: endpointString) else { continue }

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.timeoutInterval = 15.0
            request.httpBody = encodedBody

            do {
                let (data, response) = try await session.data(for: request)
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    print("Gemini model \(model) returned non-200, trying failover model...")
                    continue
                }

                let apiResponse = try JSONDecoder().decode(GeminiAPIResponse.self, from: data)
                guard let rawText = apiResponse.candidates?.first?.content?.parts?.first?.text else {
                    continue
                }

                let cleanedText = rawText
                    .replacingOccurrences(of: "```json", with: "")
                    .replacingOccurrences(of: "```", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)

                guard let jsonData = cleanedText.data(using: .utf8) else { continue }
                let result = try JSONDecoder().decode(ExtractionResult.self, from: jsonData)
                print("Successfully extracted learning deck using model: \(model)")
                return result
            } catch {
                print("Call to \(model) encountered error: \(error.localizedDescription)")
            }
        }

        errorMessage = "Offline fallback mode: check your internet connection or Gemini API key for full \(learningLanguage.englishName) analysis."
        return generateResilientFallbackDeck(
            for: transcript,
            learningLanguage: learningLanguage,
            nativeLanguage: nativeLanguage
        )
    }

    /// Language-aware offline fallback when Gemini is unreachable.
    private func generateResilientFallbackDeck(
        for transcript: String,
        learningLanguage: AppLanguage,
        nativeLanguage: AppLanguage
    ) -> ExtractionResult {
        let trimmed = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        let greeting = ChatScenario.defaultScenarios.first?.initialGreeting(for: learningLanguage) ?? trimmed

        return ExtractionResult(
            scenarioCategory: "Daily Life",
            scenarioSummary: "Offline preview of your recorded \(learningLanguage.englishName) conversation.",
            suggestedPoliteReply: greeting,
            suggestedPoliteReplyTranslation: "Connect to Gemini AI to translate into \(nativeLanguage.englishName).",
            vocabularyItems: [
                ExtractedVocabularyItem(
                    term: trimmed,
                    phoneticIpa: learningLanguage.shortName,
                    partOfSpeech: "phrase",
                    translatedMeaning: "Offline capture — reconnect for \(nativeLanguage.englishName) translation",
                    contextSentence: trimmed,
                    culturalExplanation: "Tip: Ensure your Gemini API key and internet connection are active to generate tailored \(learningLanguage.englishName) cards with \(nativeLanguage.englishName) explanations."
                )
            ]
        )
    }
}
