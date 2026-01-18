//
//  Conversation.swift
//  Lingogo
//

import Foundation

struct Conversation: Codable, Identifiable {
    let id: String
    let userId: String
    let languageCode: String
    let level: String
    let topic: String?
    let title: String?
    let messageCount: Int
    let score: Int?
    let createdAt: Date
    let updatedAt: Date?
    let messages: [ConversationMessage]?
}

struct ConversationMessage: Codable, Identifiable {
    let id: String
    let conversationId: String
    let role: MessageRole
    let content: String
    let feedback: MessageFeedback?
    let suggestedResponses: [String]?
    let audioBase64: String?
    let createdAt: Date

    var isUser: Bool {
        role == .user
    }
}

enum MessageRole: String, Codable {
    case user
    case assistant
    case system
}

struct MessageFeedback: Codable {
    let grammarScore: Int?
    let vocabularyScore: Int?
    let corrections: [Correction]?
    let suggestions: [String]?
    let encouragement: String?
}

struct Correction: Codable {
    let original: String
    let corrected: String
    let explanation: String?
}

struct ConversationResponse: Codable {
    let message: String
    let feedback: MessageFeedback?
    let suggestedResponses: [String]?
    let audioBase64: String?
}

struct Translation: Codable, Identifiable {
    let id: String
    let userId: String
    let sourceLanguage: String
    let targetLanguage: String
    let sourceText: String
    let translatedText: String
    let sourceAudioBase64: String?
    let targetAudioBase64: String?
    let createdAt: Date
    let isSaved: Bool?
}

struct TranslationRequest: Codable {
    let text: String
    let sourceLanguage: String
    let targetLanguage: String
}

struct TranslationResponse: Codable {
    let translatedText: String
    let sourceAudioBase64: String?
    let targetAudioBase64: String?
}
