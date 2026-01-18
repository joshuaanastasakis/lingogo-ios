//
//  Exercise.swift
//  Lingogo
//

import Foundation

enum ExerciseType: String, Codable {
    case multipleChoice = "multiple_choice"
    case typing = "typing"
    case matching = "matching"
    case fillBlank = "fill_blank"
    case sentenceBuilding = "sentence_building"
    case translation = "translation"
    case speaking = "speaking"
    case listening = "listening"
    case alphabet = "alphabet"
}

struct Exercise: Codable, Identifiable {
    let id: String
    let lessonId: String
    let type: ExerciseType
    let orderIndex: Int
    let content: ExerciseContent
    let primaryLexemeId: String?
    let primarySentenceId: String?
    let difficulty: Double
}

struct ExerciseContent: Codable {
    let type: String?
    let prompt: String?
    let correctAnswer: String?
    let options: [String]?
    let audioUrl: String?
    let audioText: String?
    let language: String?
    let hint: String?
    let acceptableAnswers: [String]?
    let pairs: [MatchingPair]?
    let sentence: String?
    let words: [String]?
    let targetText: String?
    let translation: String?
    let passingScore: Int?
}

struct MatchingPair: Codable {
    let left: String
    let right: String
}

struct ExerciseResult {
    let exerciseId: String
    let isCorrect: Bool
    let userAnswer: String
    let responseTimeMs: Int
    let lexemeId: String?
}

struct PracticeItem: Codable, Identifiable {
    let id: String
    let lexeme: Lexeme
    let nextReview: Date
    let strengthLevel: Int
    let halfLife: Double
}
