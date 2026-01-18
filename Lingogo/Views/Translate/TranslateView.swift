//
//  TranslateView.swift
//  Lingogo
//

import SwiftUI

struct TranslateView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var translationService = TranslationService.shared
    @State private var sourceText = ""
    @State private var translatedText = ""
    @State private var isTranslating = false
    @State private var isSourceLanguageEnglish = true
    @State private var translationHistory: [Translation] = []
    @State private var showHistory = false
    @FocusState private var isInputFocused: Bool

    var sourceLanguage: String {
        isSourceLanguageEnglish ? "English" : (languageManager.selectedLanguage?.name ?? "Greek")
    }

    var targetLanguage: String {
        isSourceLanguageEnglish ? (languageManager.selectedLanguage?.name ?? "Greek") : "English"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Language selector
                languageSelector

                // Translation areas
                ScrollView {
                    VStack(spacing: 16) {
                        // Source input
                        sourceInputArea

                        // Translate button
                        translateButton

                        // Translation result
                        if !translatedText.isEmpty {
                            translationResultArea
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Translate")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }
            }
            .sheet(isPresented: $showHistory) {
                TranslationHistoryView(history: translationHistory)
            }
            .task {
                await loadHistory()
            }
        }
    }

    private var languageSelector: some View {
        HStack {
            // Source language
            VStack {
                Text(sourceLanguage)
                    .font(.headline)
                Text("From")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)

            // Swap button
            Button {
                withAnimation {
                    isSourceLanguageEnglish.toggle()
                    // Swap texts
                    let temp = sourceText
                    sourceText = translatedText
                    translatedText = temp
                }
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.title2)
                    .foregroundColor(.green)
            }
            .padding(.horizontal)

            // Target language
            VStack {
                Text(targetLanguage)
                    .font(.headline)
                Text("To")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(Color(.systemGray6))
    }

    private var sourceInputArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(sourceLanguage)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                if !sourceText.isEmpty {
                    Button {
                        sourceText = ""
                        translatedText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }

            TextEditor(text: $sourceText)
                .frame(minHeight: 120)
                .focused($isInputFocused)
                .overlay(
                    Group {
                        if sourceText.isEmpty {
                            Text("Enter text to translate...")
                                .foregroundColor(.secondary)
                                .padding(.leading, 4)
                                .padding(.top, 8)
                                .allowsHitTesting(false)
                        }
                    },
                    alignment: .topLeading
                )

            HStack {
                Text("\(sourceText.count) characters")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Spacer()

                // Audio button for source
                if !sourceText.isEmpty {
                    Button {
                        let langCode = isSourceLanguageEnglish ? "en" : (languageManager.selectedLanguage?.code ?? "el")
                        AudioService.shared.speak(text: sourceText, language: langCode)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private var translateButton: some View {
        Button {
            Task {
                await translate()
            }
        } label: {
            HStack {
                if isTranslating {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "arrow.triangle.2.circlepath")
                }
                Text(isTranslating ? "Translating..." : "Translate")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(sourceText.isEmpty ? Color.gray : Color.green)
            .cornerRadius(12)
        }
        .disabled(sourceText.isEmpty || isTranslating)
    }

    private var translationResultArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(targetLanguage)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                // Copy button
                Button {
                    UIPasteboard.general.string = translatedText
                } label: {
                    Image(systemName: "doc.on.doc")
                        .foregroundColor(.blue)
                }
            }

            Text(translatedText)
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)

            HStack {
                Spacer()

                // Audio button for translation
                Button {
                    let langCode = isSourceLanguageEnglish ? (languageManager.selectedLanguage?.code ?? "el") : "en"
                    AudioService.shared.speak(text: translatedText, language: langCode)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private func translate() async {
        guard !sourceText.isEmpty else { return }

        isTranslating = true
        isInputFocused = false

        let sourceLang = isSourceLanguageEnglish ? "en" : (languageManager.selectedLanguage?.code ?? "el")
        let targetLang = isSourceLanguageEnglish ? (languageManager.selectedLanguage?.code ?? "el") : "en"

        do {
            let translation = try await translationService.translate(
                text: sourceText,
                sourceLang: sourceLang,
                targetLang: targetLang
            )
            translatedText = translation.translatedText
            translationHistory.insert(translation, at: 0)
        } catch {
            print("Translation error: \(error)")
            translatedText = "Translation failed. Please try again."
        }

        isTranslating = false
    }

    private func loadHistory() async {
        do {
            translationHistory = try await translationService.fetchHistory()
        } catch {
            print("Error loading history: \(error)")
        }
    }
}

struct TranslationHistoryView: View {
    let history: [Translation]
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                if history.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("No translation history")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 50)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(history) { translation in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(translation.sourceText)
                                .font(.headline)

                            Text(translation.translatedText)
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            HStack {
                                Text("\(translation.sourceLang) → \(translation.targetLang)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)

                                Spacer()

                                if let date = translation.createdAt {
                                    Text(date, style: .relative)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    TranslateView()
        .environmentObject(LanguageManager.shared)
}
