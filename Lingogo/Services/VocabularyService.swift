//
//  VocabularyService.swift
//  Lingogo
//

import Foundation

class VocabularyService {
    static let shared = VocabularyService()

    private init() {}

    func fetchVocabulary(languageCode: String) async throws -> [VocabularyItem] {
        let queryItems = [URLQueryItem(name: "language", value: languageCode)]
        return try await APIClient.shared.get("/vocabulary", queryItems: queryItems)
    }

    func fetchPracticeItems(languageCode: String, limit: Int = 10) async throws -> [PracticeItem] {
        let queryItems = [
            URLQueryItem(name: "language", value: languageCode),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        return try await APIClient.shared.get("/practice", queryItems: queryItems)
    }

    func updateProgress(lexemeId: String, isCorrect: Bool, responseTimeMs: Int) async throws {
        struct ProgressUpdate: Encodable {
            let lexemeId: String
            let isCorrect: Bool
            let responseTimeMs: Int
        }

        let _: SuccessResponse = try await APIClient.shared.post(
            "/progress",
            body: ProgressUpdate(lexemeId: lexemeId, isCorrect: isCorrect, responseTimeMs: responseTimeMs)
        )
    }
}
