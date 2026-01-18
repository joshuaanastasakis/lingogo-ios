//
//  ConversationService.swift
//  Lingogo
//

import Foundation

class ConversationService {
    static let shared = ConversationService()

    private init() {}

    func fetchConversations(languageCode: String) async throws -> [Conversation] {
        let queryItems = [URLQueryItem(name: "language", value: languageCode)]
        return try await APIClient.shared.get("/conversations", queryItems: queryItems)
    }

    func fetchConversation(id: String) async throws -> Conversation {
        return try await APIClient.shared.get("/conversations/\(id)")
    }

    func createConversation(languageCode: String, level: String, topic: String?) async throws -> Conversation {
        struct CreateRequest: Encodable {
            let languageCode: String
            let level: String
            let topic: String?
        }

        return try await APIClient.shared.post(
            "/conversations",
            body: CreateRequest(languageCode: languageCode, level: level, topic: topic)
        )
    }

    func sendMessage(conversationId: String, message: String) async throws -> ConversationResponse {
        struct MessageRequest: Encodable {
            let message: String
        }

        return try await APIClient.shared.put(
            "/conversations/\(conversationId)",
            body: MessageRequest(message: message)
        )
    }

    func deleteConversation(id: String) async throws {
        try await APIClient.shared.delete("/conversations/\(id)")
    }
}
