import Foundation

/// Service orchestrating dynamic AI conversation roleplay, real-time grammar feedback,
/// and on-demand lexical word inspection for any target/native language pair.
@MainActor
public final class GeminiChatService: ObservableObject {
    @Published public var messages: [ChatMessage] = []
    @Published public var isSending: Bool = false
    @Published public var errorMessage: String? = nil
    @Published public var activeScenario: ChatScenario

    private let session: URLSession

    public init(
        scenario: ChatScenario = ChatScenario.defaultScenarios[0],
        learningLanguage: AppLanguage = .english,
        session: URLSession = .shared
    ) {
        self.activeScenario = scenario
        self.session = session
        resetScenario(to: scenario, learningLanguage: learningLanguage)
    }

    /// Resets the conversation to a scenario and seeds the initial greeting in the target learning language.
    public func resetScenario(to scenario: ChatScenario, learningLanguage: AppLanguage) {
        self.activeScenario = scenario
        self.messages = [
            ChatMessage(role: .assistant, content: scenario.initialGreeting(for: learningLanguage))
        ]
        self.errorMessage = nil
    }

    /// Sends a user message and fetches the AI's roleplay response in `learningLanguage`
    /// with grammar coaching and translation in `nativeLanguage`.
    public func sendUserMessage(
        _ text: String,
        learningLanguage: AppLanguage,
        nativeLanguage: AppLanguage
    ) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let userMessage = ChatMessage(role: .user, content: trimmed)
        messages.append(userMessage)

        isSending = true
        errorMessage = nil
        defer { isSending = false }

        do {
            let result = try await callGeminiForReply(
                history: messages,
                scenario: activeScenario,
                learningLanguage: learningLanguage,
                nativeLanguage: nativeLanguage
            )
            let assistantMessage = ChatMessage(
                role: .assistant,
                content: result.reply,
                grammarFeedback: result.grammarFeedback,
                nativeTranslation: result.nativeTranslation
            )
            messages.append(assistantMessage)
        } catch {
            print("Gemini chat error: \(error.localizedDescription)")
            self.errorMessage = "Could not connect to AI. Please check your internet or API key."
        }
    }

    /// Inspects a tapped word in `learningLanguage` to provide definition, usage,
    /// examples, and cultural etiquette in `nativeLanguage`.
    public func inspectWord(
        term: String,
        in contextSentence: String,
        learningLanguage: AppLanguage,
        nativeLanguage: AppLanguage
    ) async -> WordInspection {
        let cleanTerm = term
            .trimmingCharacters(in: .punctuationCharacters)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // 1. Check instant local dictionary when learning English with Chinese/Spanish native language
        if learningLanguage == .english,
           let cached = localEnglishInspectionLookup(
            for: cleanTerm,
            context: contextSentence,
            nativeLanguage: nativeLanguage
           ) {
            return cached
        }

        // 2. Fetch rich contextual analysis from Gemini API for any language pair
        if let online = try? await callGeminiForWordInspection(
            term: cleanTerm,
            context: contextSentence,
            learningLanguage: learningLanguage,
            nativeLanguage: nativeLanguage
        ) {
            return online
        }

        // 3. Language-neutral graceful fallback
        return WordInspection(
            term: cleanTerm,
            phoneticIpa: learningLanguage.shortName,
            partOfSpeech: "term",
            definition: "Reconnect to Gemini AI for a \(nativeLanguage.englishName) definition of \"\(cleanTerm)\".",
            contextSentence: contextSentence,
            practicalExamples: [contextSentence],
            culturalTip: "Tap the speaker button above to hear \"\(cleanTerm)\" pronounced in \(learningLanguage.englishName)."
        )
    }

    // MARK: - Private Gemini API Calls

    private struct GeminiChatResult {
        let reply: String
        let grammarFeedback: String?
        let nativeTranslation: String?
    }

    private func callGeminiForReply(
        history: [ChatMessage],
        scenario: ChatScenario,
        learningLanguage: AppLanguage,
        nativeLanguage: AppLanguage
    ) async throws -> GeminiChatResult {
        let apiKey = APIConfig.geminiAPIKey
        let activeModels = ["gemini-3.6-flash", "gemini-3.5-flash-lite"]

        let systemPrompt = """
        You are DayBySay AI, an empathetic, supportive, and dynamic conversation practice partner helping a learner practice everyday spoken \(learningLanguage.englishName) (\(learningLanguage.displayName)).

        Current Scenario: "\(scenario.title)"
        Your Roleplay Persona: \(scenario.roleplayPersona)
        Target Language Being Learned (MUST speak roleplayReply in this language): \(learningLanguage.englishName) (\(learningLanguage.displayName))
        Learner's Native Language (MUST write nativeTranslation and grammarFeedback explanations in this language): \(nativeLanguage.englishName) (\(nativeLanguage.displayName))

        You must respond in strict JSON matching this exact schema:
        {
          "roleplayReply": "Spoken \(learningLanguage.englishName) in-character reply (1 to 3 clear, natural sentences)",
          "grammarFeedback": "Optional string or null. If the learner made a grammar, vocabulary, or phrasing mistake in \(learningLanguage.englishName), write a gentle, encouraging tip in \(nativeLanguage.displayName) showing the natural \(learningLanguage.englishName) phrasing. If their input was natural, set to null.",
          "nativeTranslation": "Concise translation of roleplayReply in \(nativeLanguage.displayName)"
        }

        CRITICAL TEACHING RULES:
        1. TARGET LANGUAGE ONLY FOR ROLEPLAY: Always write "roleplayReply" naturally in \(learningLanguage.englishName).
        2. DYNAMIC & CONTEXTUAL: NEVER give canned or repetitive answers. React directly and specifically to what the learner just said or asked.
        3. OFF-TOPIC HANDLING: If the learner shifts the topic (e.g. weather, personal questions, or jokes), react naturally and warmly in character in \(learningLanguage.englishName) and tie it back gently.
        4. GRAMMAR COACHING: When you detect an unnatural phrasing or grammar error, provide constructive feedback in \(nativeLanguage.displayName) inside grammarFeedback.
        5. ACCESSIBILITY: Keep roleplayReply concise (1-3 sentences) so the learner is not overwhelmed.
        6. \(scenario.systemInstructions)
        """

        var contents: [[String: Any]] = []
        for msg in history {
            contents.append([
                "role": msg.role == .user ? "user" : "model",
                "parts": [["text": msg.content]]
            ])
        }

        let requestBody: [String: Any] = [
            "system_instruction": [
                "parts": [["text": systemPrompt]]
            ],
            "contents": contents,
            "generationConfig": [
                "responseMimeType": "application/json",
                "temperature": 0.7,
                "maxOutputTokens": 350
            ]
        ]

        let jsonData = try JSONSerialization.data(withJSONObject: requestBody)

        for modelName in activeModels {
            guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(modelName):generateContent?key=\(apiKey)") else {
                continue
            }

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = jsonData
            request.timeoutInterval = 12.0

            do {
                let (data, response) = try await session.data(for: request)
                if let http = response as? HTTPURLResponse, http.statusCode == 200 {
                    if let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let candidates = root["candidates"] as? [[String: Any]],
                       let first = candidates.first,
                       let contentObj = first["content"] as? [String: Any],
                       let parts = contentObj["parts"] as? [[String: Any]],
                       let jsonString = parts.first?["text"] as? String {

                        let cleaned = jsonString
                            .replacingOccurrences(of: "```json", with: "")
                            .replacingOccurrences(of: "```", with: "")
                            .trimmingCharacters(in: .whitespacesAndNewlines)

                        if let parsedData = cleaned.data(using: .utf8),
                           let parsedDict = try? JSONSerialization.jsonObject(with: parsedData) as? [String: Any] {
                            let reply = (parsedDict["roleplayReply"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                            let grammar = parsedDict["grammarFeedback"] as? String
                            let translation = parsedDict["nativeTranslation"] as? String

                            if !reply.isEmpty {
                                return GeminiChatResult(
                                    reply: reply,
                                    grammarFeedback: grammar,
                                    nativeTranslation: translation
                                )
                            }
                        }
                    }
                }
            } catch {
                continue
            }
        }

        // Offline fallback if Gemini cannot be reached
        return GeminiChatResult(
            reply: scenario.initialGreeting(for: learningLanguage),
            grammarFeedback: nil,
            nativeTranslation: "Offline mode: check your internet or Gemini API key to continue live \(learningLanguage.englishName) roleplay."
        )
    }

    private func callGeminiForWordInspection(
        term: String,
        context: String,
        learningLanguage: AppLanguage,
        nativeLanguage: AppLanguage
    ) async throws -> WordInspection {
        let apiKey = APIConfig.geminiAPIKey
        guard !apiKey.isEmpty else { throw NSError(domain: "DayBySay", code: 401) }

        let prompt = """
        Analyze this \(learningLanguage.englishName) word or phrase used in a conversation: "\(term)"
        Spoken in sentence (\(learningLanguage.englishName)): "\(context)"
        Target language being learned: \(learningLanguage.englishName) (\(learningLanguage.displayName))
        Learner's native language for definitions and cultural tips: \(nativeLanguage.englishName) (\(nativeLanguage.displayName))

        Return ONLY valid JSON matching this schema:
        {
          "phoneticIpa": "\(learningLanguage.pronunciationPromptHint)",
          "partOfSpeech": "noun/verb/phrase/adjective",
          "definition": "Clear concise meaning/translation in \(nativeLanguage.displayName)",
          "practicalExamples": ["Natural example sentence 1 in \(learningLanguage.englishName)", "Natural example sentence 2 in \(learningLanguage.englishName)"],
          "culturalTip": "1-2 sentences in \(nativeLanguage.displayName) explaining how and when native \(learningLanguage.englishName) speakers use this word and any etiquette tips."
        }
        """

        let requestBody: [String: Any] = [
            "contents": [
                ["parts": [["text": prompt]]]
            ],
            "generationConfig": [
                "responseMimeType": "application/json",
                "temperature": 0.2
            ]
        ]

        let jsonData = try JSONSerialization.data(withJSONObject: requestBody)

        for modelName in ["gemini-3.6-flash", "gemini-3.5-flash-lite"] {
            guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(modelName):generateContent?key=\(apiKey)") else {
                continue
            }

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = jsonData
            request.timeoutInterval = 8.0

            do {
                let (data, response) = try await session.data(for: request)
                if let http = response as? HTTPURLResponse, http.statusCode == 200,
                   let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let candidates = root["candidates"] as? [[String: Any]],
                   let first = candidates.first,
                   let contentObj = first["content"] as? [String: Any],
                   let parts = contentObj["parts"] as? [[String: Any]],
                   let jsonText = parts.first?["text"] as? String {

                    let cleaned = jsonText
                        .replacingOccurrences(of: "```json", with: "")
                        .replacingOccurrences(of: "```", with: "")
                        .trimmingCharacters(in: .whitespacesAndNewlines)

                    if let parsedData = cleaned.data(using: .utf8),
                       let dict = try? JSONSerialization.jsonObject(with: parsedData) as? [String: Any] {
                        return WordInspection(
                            term: term,
                            phoneticIpa: dict["phoneticIpa"] as? String ?? "/\(term.lowercased())/",
                            partOfSpeech: dict["partOfSpeech"] as? String ?? "phrase",
                            definition: dict["definition"] as? String ?? term,
                            contextSentence: context,
                            practicalExamples: dict["practicalExamples"] as? [String] ?? [context],
                            culturalTip: dict["culturalTip"] as? String ?? "Common spoken expression in \(learningLanguage.englishName)."
                        )
                    }
                }
            } catch {
                continue
            }
        }

        throw NSError(domain: "DayBySay", code: 500)
    }

    // MARK: - Instant Local Dictionary (Only for English target + Chinese/Spanish native)

    private func localEnglishInspectionLookup(
        for term: String,
        context: String,
        nativeLanguage: AppLanguage
    ) -> WordInspection? {
        guard nativeLanguage == .simplifiedChinese ||
                nativeLanguage == .traditionalChinese ||
                nativeLanguage == .spanish else {
            return nil
        }

        let key = term.lowercased()

        let dict: [String: (ipa: String, pos: String, defZh: String, defEs: String, examples: [String], tipZh: String, tipEs: String)] = [
            "copay": (
                "/ˈkoʊpeɪ/",
                "noun",
                "共付额 (就医门诊自付定额)",
                "Copago (pago fijo de consulta)",
                [
                    "Do you have a $20 copay for today's doctor visit?",
                    "Your insurance covers the prescription after the copay."
                ],
                "在美国看医生或拿药时，医保通常要求患者在诊所前台先支付一笔固定的现金或刷卡费用，称为 Copay。",
                "En el sistema médico de EE.UU., el copago es una tarifa fija que se paga en recepción antes de ver al médico."
            ),
            "prescription": (
                "/prɪˈskrɪpʃən/",
                "noun",
                "处方药",
                "Receta médica",
                [
                    "I am here to pick up my prescription.",
                    "The doctor sent the prescription directly to the pharmacy."
                ],
                "在美国，大部分药物必须有执照医生的处方才能在药房调剂配药，不能在货架上直接拿。",
                "En EE.UU., la mayoría de los medicamentos requieren una receta de un médico antes de recogerlos en la farmacia."
            ),
            "transfer": (
                "/ˈtrænsfər/",
                "noun / verb",
                "换乘票 / 转乘",
                "Boleto de transferencia / Transbordo",
                [
                    "Can I get a transfer ticket for the next bus?",
                    "This transfer is valid for two hours across the subway."
                ],
                "乘坐公交时向司机索要 'transfer'，可以在规定时限内免费或优惠换乘另一辆公交或地铁。",
                "Al subir al autobús, pedir un 'transfer' le permite cambiar a otra ruta de autobús o tren dentro de 2 horas."
            ),
            "plastic": (
                "/ˈplæstɪk/",
                "noun / adj",
                "塑料袋",
                "Bolsa de plástico",
                [
                    "Would you like paper or plastic bags?",
                    "Many states now charge a 5-cent fee for plastic bags."
                ],
                "超市收银员常问 'Paper or plastic?'。很多地方为环保鼓励自备购物袋（Reusable bags）。",
                "Los cajeros suelen preguntar '¿Papel o plástico?'. Varios estados cobran por las bolsas de plástico."
            ),
            "appointment": (
                "/əˈpɔɪntmənt/",
                "noun",
                "预约 / 门诊挂号",
                "Cita previa",
                [
                    "I have an appointment at 10:30 AM with Dr. Miller.",
                    "Please call 24 hours in advance to cancel your appointment."
                ],
                "在美国看病绝大部分必须提前预约（Appointment），无预约直接去普通诊所通常无法接诊。",
                "En EE.UU. casi todas las consultas médicas requieren cita previa; presentarse sin cita suele no ser admitido."
            )
        ]

        guard let entry = dict[key] else { return nil }

        let isZh = nativeLanguage == .simplifiedChinese || nativeLanguage == .traditionalChinese
        return WordInspection(
            term: term,
            phoneticIpa: entry.ipa,
            partOfSpeech: entry.pos,
            definition: isZh ? entry.defZh : entry.defEs,
            contextSentence: context,
            practicalExamples: entry.examples,
            culturalTip: isZh ? entry.tipZh : entry.tipEs
        )
    }
}
