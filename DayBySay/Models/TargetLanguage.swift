import Foundation
import SwiftUI

/// Supported languages across DayBySay, each paired with verified iOS Speech Recognition
/// and AVSpeechSynthesizer locales.
public enum AppLanguage: String, CaseIterable, Identifiable, Codable {
    case english = "en"
    case spanish = "es"
    case simplifiedChinese = "zh-Hans"
    case traditionalChinese = "zh-Hant"
    case french = "fr"
    case japanese = "ja"
    case korean = "ko"
    case german = "de"
    case italian = "it"
    case portuguese = "pt"
    case vietnamese = "vi"
    case arabic = "ar"
    case hindi = "hi"
    case russian = "ru"
    case tagalog = "tl"

    public var id: String { rawValue }

    /// Full native + English display name shown in language pickers and AI prompts.
    public var displayName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español (Spanish)"
        case .simplifiedChinese: return "简体中文 (Chinese Simplified)"
        case .traditionalChinese: return "繁體中文 (Chinese Traditional)"
        case .french: return "Français (French)"
        case .japanese: return "日本語 (Japanese)"
        case .korean: return "한국어 (Korean)"
        case .german: return "Deutsch (German)"
        case .italian: return "Italiano (Italian)"
        case .portuguese: return "Português (Portuguese)"
        case .vietnamese: return "Tiếng Việt (Vietnamese)"
        case .arabic: return "العربية (Arabic)"
        case .hindi: return "हिन्दी (Hindi)"
        case .russian: return "Русский (Russian)"
        case .tagalog: return "Tagalog (Filipino)"
        }
    }

    /// Clean English name used in dynamic labels and Gemini prompt instructions.
    public var englishName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Spanish"
        case .simplifiedChinese: return "Simplified Chinese"
        case .traditionalChinese: return "Traditional Chinese"
        case .french: return "French"
        case .japanese: return "Japanese"
        case .korean: return "Korean"
        case .german: return "German"
        case .italian: return "Italian"
        case .portuguese: return "Portuguese"
        case .vietnamese: return "Vietnamese"
        case .arabic: return "Arabic"
        case .hindi: return "Hindi"
        case .russian: return "Russian"
        case .tagalog: return "Tagalog"
        }
    }

    /// Compact native label for toolbar pills.
    public var shortName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .simplifiedChinese: return "简体中文"
        case .traditionalChinese: return "繁體中文"
        case .french: return "Français"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .german: return "Deutsch"
        case .italian: return "Italiano"
        case .portuguese: return "Português"
        case .vietnamese: return "Tiếng Việt"
        case .arabic: return "العربية"
        case .hindi: return "हिन्दी"
        case .russian: return "Русский"
        case .tagalog: return "Tagalog"
        }
    }

    public var flagEmoji: String {
        switch self {
        case .english: return "🇺🇸"
        case .spanish: return "🇪🇸"
        case .simplifiedChinese: return "🇨🇳"
        case .traditionalChinese: return "🇹🇼"
        case .french: return "🇫🇷"
        case .japanese: return "🇯🇵"
        case .korean: return "🇰🇷"
        case .german: return "🇩🇪"
        case .italian: return "🇮🇹"
        case .portuguese: return "🇧🇷"
        case .vietnamese: return "🇻🇳"
        case .arabic: return "🇸🇦"
        case .hindi: return "🇮🇳"
        case .russian: return "🇷🇺"
        case .tagalog: return "🇵🇭"
        }
    }

    /// BCP-47 identifier used by AVSpeechSynthesisVoice.
    public var ttsLocale: String {
        switch self {
        case .english: return "en-US"
        case .spanish: return "es-US"
        case .simplifiedChinese: return "zh-CN"
        case .traditionalChinese: return "zh-TW"
        case .french: return "fr-FR"
        case .japanese: return "ja-JP"
        case .korean: return "ko-KR"
        case .german: return "de-DE"
        case .italian: return "it-IT"
        case .portuguese: return "pt-BR"
        case .vietnamese: return "vi-VN"
        case .arabic: return "ar-SA"
        case .hindi: return "hi-IN"
        case .russian: return "ru-RU"
        case .tagalog: return "fil-PH"
        }
    }

    /// BCP-47 identifier used by SFSpeechRecognizer.
    public var speechLocale: String {
        switch self {
        case .english: return "en-US"
        case .spanish: return "es-US"
        case .simplifiedChinese: return "zh-CN"
        case .traditionalChinese: return "zh-TW"
        case .french: return "fr-FR"
        case .japanese: return "ja-JP"
        case .korean: return "ko-KR"
        case .german: return "de-DE"
        case .italian: return "it-IT"
        case .portuguese: return "pt-BR"
        case .vietnamese: return "vi-VN"
        case .arabic: return "ar-SA"
        case .hindi: return "hi-IN"
        case .russian: return "ru-RU"
        case .tagalog: return "fil-PH"
        }
    }

    /// Whether words are typically written without whitespace boundaries.
    public var usesScriptWordSegmentation: Bool {
        switch self {
        case .simplifiedChinese, .traditionalChinese, .japanese:
            return true
        default:
            return false
        }
    }

    /// Pronunciation hint requested from Gemini (e.g. Pinyin/Romaji + IPA where helpful).
    public var pronunciationPromptHint: String {
        switch self {
        case .simplifiedChinese, .traditionalChinese:
            return "Pinyin with tone marks and/or IPA (e.g., nǐ hǎo /ni˧˩ xaʊ̯˨˩˦/)"
        case .japanese:
            return "Hiragana reading + Romaji (e.g., ありがとう / arigatou)"
        case .korean:
            return "Revised Romanization + IPA (e.g., annyeonghaseyo)"
        case .arabic:
            return "Transliteration + IPA"
        case .hindi:
            return "Romanized pronunciation + IPA"
        case .russian:
            return "Romanized pronunciation + IPA"
        default:
            return "Standard IPA pronunciation"
        }
    }

    /// Resolves a stored language code back to an AppLanguage with graceful fallback.
    public static func from(code: String, fallback: AppLanguage = .english) -> AppLanguage {
        if let exact = AppLanguage(rawValue: code) {
            return exact
        }
        let lower = code.lowercased()
        if lower.hasPrefix("zh-hant") || lower.hasPrefix("zh-tw") || lower.hasPrefix("zh-hk") {
            return .traditionalChinese
        }
        if lower.hasPrefix("zh") {
            return .simplifiedChinese
        }
        if lower.hasPrefix("fil") || lower.hasPrefix("tl") {
            return .tagalog
        }
        let prefix = String(lower.prefix(2))
        return AppLanguage.allCases.first { $0.rawValue.lowercased() == prefix } ?? fallback
    }
}

/// Backward-compatible alias so existing references continue to compile.
public typealias TargetLanguage = AppLanguage

// MARK: - App-Wide Language Preferences

/// Shared observable settings storing the language the user wants to learn (`learningLanguage`)
/// and the user's native language for translations/explanations (`nativeLanguage`).
@MainActor
public final class LanguageSettings: ObservableObject {
    private static let learningKey = "daybysay.learningLanguage"
    private static let nativeKey = "daybysay.nativeLanguage"

    /// The target language the user wants to learn (used for STT, TTS, AI Chat, and flashcards).
    @Published public var learningLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(learningLanguage.rawValue, forKey: Self.learningKey)
        }
    }

    /// The user's native language (used for translations, definitions, and cultural tips).
    @Published public var nativeLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(nativeLanguage.rawValue, forKey: Self.nativeKey)
        }
    }

    public init() {
        let savedLearning = UserDefaults.standard.string(forKey: Self.learningKey)
            .flatMap { AppLanguage(rawValue: $0) }
        let savedNative = UserDefaults.standard.string(forKey: Self.nativeKey)
            .flatMap { AppLanguage(rawValue: $0) }

        if let savedLearning, let savedNative {
            self.learningLanguage = savedLearning
            self.nativeLanguage = savedNative
        } else {
            let deviceCode = Locale.preferredLanguages.first ?? "en"
            let inferredNative = savedNative ?? AppLanguage.from(code: deviceCode, fallback: .english)
            let defaultLearning: AppLanguage = inferredNative == .english ? .spanish : .english
            self.nativeLanguage = inferredNative
            self.learningLanguage = savedLearning ?? defaultLearning
        }
    }

    /// Updates the language being learned; swaps automatically if it matches the native language.
    public func setLearningLanguage(_ language: AppLanguage) {
        if language == nativeLanguage {
            nativeLanguage = learningLanguage
        }
        learningLanguage = language
    }

    /// Updates the native language; swaps automatically if it matches the language being learned.
    public func setNativeLanguage(_ language: AppLanguage) {
        if language == learningLanguage {
            learningLanguage = nativeLanguage
        }
        nativeLanguage = language
    }

    /// Swaps native and learning languages in one tap.
    public func swapLanguages() {
        let previousLearning = learningLanguage
        learningLanguage = nativeLanguage
        nativeLanguage = previousLearning
    }
}

// MARK: - Reusable Dual-Language Picker UI

/// Compact toolbar pill showing the active Native → Learning language pair.
public struct LanguagePairButton: View {
    @ObservedObject public var languageSettings: LanguageSettings
    public let action: () -> Void

    public init(languageSettings: LanguageSettings, action: @escaping () -> Void) {
        self.languageSettings = languageSettings
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(languageSettings.nativeLanguage.flagEmoji)
                Image(systemName: "arrow.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.secondary)
                Text(languageSettings.learningLanguage.flagEmoji)
                Text(languageSettings.learningLanguage.shortName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(.secondarySystemBackground))
            .clipShape(Capsule())
        }
        .accessibilityLabel("Learning \(languageSettings.learningLanguage.englishName) from \(languageSettings.nativeLanguage.englishName)")
    }
}

/// Modal sheet letting the user pick both their Target Language (learning) and Native Language.
public struct LanguageSettingsSheet: View {
    @ObservedObject public var languageSettings: LanguageSettings
    @Environment(\.dismiss) private var dismiss

    private enum SelectionTab: String, CaseIterable {
        case learning = "I Want to Learn"
        case native = "My Native Language"
    }

    @State private var activeTab: SelectionTab = .learning

    public init(languageSettings: LanguageSettings) {
        self.languageSettings = languageSettings
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Active Language Pair Summary + Swap Button
                HStack(spacing: 12) {
                    languageSummaryCard(
                        label: "NATIVE",
                        language: languageSettings.nativeLanguage,
                        isActive: activeTab == .native
                    ) {
                        activeTab = .native
                    }

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            languageSettings.swapLanguages()
                        }
                    } label: {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.blue)
                            .frame(width: 38, height: 38)
                            .background(Color.blue.opacity(0.12))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Swap native and target languages")

                    languageSummaryCard(
                        label: "LEARNING",
                        language: languageSettings.learningLanguage,
                        isActive: activeTab == .learning
                    ) {
                        activeTab = .learning
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGroupedBackground))

                Picker("Language Role", selection: $activeTab) {
                    ForEach(SelectionTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
                .background(Color(.systemGroupedBackground))

                List(AppLanguage.allCases) { language in
                    let isSelected = activeTab == .learning
                        ? languageSettings.learningLanguage == language
                        : languageSettings.nativeLanguage == language

                    Button {
                        if activeTab == .learning {
                            languageSettings.setLearningLanguage(language)
                        } else {
                            languageSettings.setNativeLanguage(language)
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text(language.flagEmoji)
                                .font(.system(size: 24))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(language.displayName)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.primary)
                                if activeTab == .learning && language == languageSettings.nativeLanguage {
                                    Text("Currently your native language (selecting will swap)")
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                } else if activeTab == .native && language == languageSettings.learningLanguage {
                                    Text("Currently your target language (selecting will swap)")
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.system(size: 20))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Language Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func languageSummaryCard(
        label: String,
        language: AppLanguage,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(label)
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundColor(isActive ? .blue : .secondary)
                    .tracking(0.5)
                HStack(spacing: 6) {
                    Text(language.flagEmoji)
                        .font(.system(size: 20))
                    Text(language.shortName)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 8)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isActive ? Color.blue : Color.primary.opacity(0.08), lineWidth: isActive ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}
