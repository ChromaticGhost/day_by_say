import SwiftUI
import SwiftData

/// Word Bank screen displaying all vocabulary cards collected from AI Chat and Live Listen
/// across any languages the user is learning.
public struct WordBankDeckView: View {
    @EnvironmentObject private var languageSettings: LanguageSettings
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \VocabularyCard.nextDueAt, order: .forward) private var cards: [VocabularyCard]
    @StateObject private var speechSynthesizer = SpeechSynthesizerService()

    @State private var searchText: String = ""
    @State private var filterDueOnly: Bool = false
    @State private var selectedLanguageFilter: AppLanguage? = nil
    @State private var showingLanguageSheet: Bool = false

    public init() {}

    /// Distinct learning languages present in the user's saved Word Bank.
    private var savedLanguages: [AppLanguage] {
        var seen = Set<AppLanguage>()
        var ordered: [AppLanguage] = []
        for card in cards {
            let lang = card.learningLanguage
            if seen.insert(lang).inserted {
                ordered.append(lang)
            }
        }
        return ordered
    }

    private var filteredCards: [VocabularyCard] {
        cards.filter { card in
            if let langFilter = selectedLanguageFilter, card.learningLanguage != langFilter {
                return false
            }

            let matchesSearch = searchText.isEmpty ||
                card.term.localizedCaseInsensitiveContains(searchText) ||
                card.translatedMeaning.localizedCaseInsensitiveContains(searchText)

            if filterDueOnly {
                return matchesSearch && card.nextDueAt <= Date()
            }
            return matchesSearch
        }
    }

    private var dueCount: Int {
        cards.filter { $0.nextDueAt <= Date() }.count
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Top Statistics Card
                statsHeader

                // Filter Bar (Due Only + Multi-Language Filter)
                filterBar

                Divider()

                // Card List
                if filteredCards.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(filteredCards) { card in
                            cardRow(card)
                        }
                        .onDelete(perform: deleteCards)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Word Bank")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search saved words")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    LanguagePairButton(languageSettings: languageSettings) {
                        showingLanguageSheet = true
                    }
                }
            }
            .sheet(isPresented: $showingLanguageSheet) {
                LanguageSettingsSheet(languageSettings: languageSettings)
            }
        }
    }

    // MARK: - Header Stats

    private var statsHeader: some View {
        HStack(spacing: 12) {
            statBadge(
                title: "Total Saved",
                count: "\(cards.count)",
                icon: "character.book.closed.fill",
                color: .blue
            )

            statBadge(
                title: "Due for Review",
                count: "\(dueCount)",
                icon: "clock.arrow.circlepath",
                color: .orange
            )

            statBadge(
                title: "Mastered",
                count: "\(cards.filter { $0.isMastered }.count)",
                icon: "checkmark.seal.fill",
                color: .green
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(uiColor: .systemBackground))
    }

    private func statBadge(title: String, count: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 14))
                Spacer()
                Text(count)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }

            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        VStack(spacing: 8) {
            HStack {
                Toggle(isOn: $filterDueOnly) {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundColor(.orange)
                        Text("Due for Review Only")
                            .font(.system(size: 13, weight: .semibold))
                    }
                }
                .toggleStyle(.button)
                .tint(.orange)

                Spacer()
            }
            .padding(.horizontal, 16)

            if savedLanguages.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        languageFilterChip(title: "All Languages", isSelected: selectedLanguageFilter == nil) {
                            selectedLanguageFilter = nil
                        }
                        ForEach(savedLanguages) { lang in
                            languageFilterChip(
                                title: "\(lang.flagEmoji) \(lang.shortName)",
                                isSelected: selectedLanguageFilter == lang
                            ) {
                                selectedLanguageFilter = lang
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
        .padding(.vertical, 6)
    }

    private func languageFilterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.secondarySystemBackground))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Card Row

    private func cardRow(_ card: VocabularyCard) -> some View {
        let cardLang = card.learningLanguage

        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(cardLang.flagEmoji)
                            .font(.system(size: 15))

                        Text(card.term)
                            .font(.system(size: 19, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)

                        Text(card.partOfSpeech.uppercased())
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.12))
                            .foregroundColor(.blue)
                            .clipShape(Capsule())
                    }

                    Text(card.phoneticIpa)
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundColor(.secondary)
                }

                Spacer()

                // Pronunciation Audio Button in this card's target language
                Button {
                    speechSynthesizer.speak(card.term, in: cardLang)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                        .frame(width: 38, height: 38)
                        .background(Color.blue.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Listen to \(card.term) in \(cardLang.englishName)")
            }

            // Definition
            Text(card.translatedMeaning)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.primary)

            // Context sentence
            if !card.contextSentence.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    Text("Context:")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.secondary)
                    Text("\"\(card.contextSentence)\"")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .italic()
                }
            }

            // Cultural note
            if !card.culturalExplanation.isEmpty {
                Text(card.culturalExplanation)
                    .font(.system(size: 12))
                    .foregroundColor(.teal)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.teal.opacity(0.08))
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "star.bubble")
                .font(.system(size: 54))
                .foregroundColor(.secondary.opacity(0.5))

            Text("No Words in Word Bank Yet")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)

            Text("Practice \(languageSettings.learningLanguage.englishName) with AI Chat or Live Listen,\nthen tap any word to save it here!")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding(24)
    }

    // MARK: - Delete

    private func deleteCards(at offsets: IndexSet) {
        for index in offsets {
            let card = filteredCards[index]
            modelContext.delete(card)
        }
        try? modelContext.save()
    }
}
