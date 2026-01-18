//
//  TranslationService.swift
//  Lingogo
//

import Foundation

class TranslationService {
    static let shared = TranslationService()

    private init() {}

    func translate(text: String, from sourceLanguage: String, to targetLanguage: String) async throws -> TranslationResponse {
        return try await APIClient.shared.post(
            "/translate",
            body: TranslationRequest(text: text, sourceLanguage: sourceLanguage, targetLanguage: targetLanguage)
        )
    }

    func fetchHistory(limit: Int = 20) async throws -> [Translation] {
        let queryItems = [URLQueryItem(name: "limit", value: String(limit))]
        return try await APIClient.shared.get("/translate", queryItems: queryItems)
    }

    func saveToVocabulary(translationId: String) async throws {
        struct SaveRequest: Encodable {
            let translationId: String
        }

        let _: SuccessResponse = try await APIClient.shared.post(
            "/translate/vocabulary",
            body: SaveRequest(translationId: translationId)
        )
    }
}
