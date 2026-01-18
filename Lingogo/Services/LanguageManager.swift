//
//  LanguageManager.swift
//  Lingogo
//

import Foundation

@MainActor
class LanguageManager: ObservableObject {
    static let shared = LanguageManager()

    @Published var availableLanguages: [Language] = []
    @Published var selectedLanguage: Language?
    @Published var isLoading = false
    @Published var error: String?

    private let userDefaults = UserDefaults.standard
    private let selectedLanguageKey = "selectedLanguageCode"

    private init() {
        // Set default languages
        availableLanguages = [.greek, .spanish, .german]

        // Load saved selection
        if let savedCode = userDefaults.string(forKey: selectedLanguageKey),
           let language = availableLanguages.first(where: { $0.code == savedCode }) {
            selectedLanguage = language
        }
    }

    func fetchLanguages() async {
        isLoading = true
        error = nil

        do {
            let languages: [Language] = try await APIClient.shared.get("/languages")
            self.availableLanguages = languages.filter { $0.isActive }

            // Update selected language if it still exists
            if let selected = selectedLanguage,
               !availableLanguages.contains(where: { $0.code == selected.code }) {
                selectedLanguage = availableLanguages.first
            }
        } catch {
            self.error = error.localizedDescription
            // Keep default languages on error
        }

        isLoading = false
    }

    func selectLanguage(_ language: Language) {
        selectedLanguage = language
        userDefaults.set(language.code, forKey: selectedLanguageKey)
    }

    func selectLanguage(code: String) {
        if let language = availableLanguages.first(where: { $0.code == code }) {
            selectLanguage(language)
        }
    }
}
