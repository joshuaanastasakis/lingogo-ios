//
//  Lexeme.swift
//  Lingogo
//

import Foundation

struct Lexeme: Codable, Identifiable {
    let id: String
    let languageCode: String?
    let level: String
    let greek: String?
    let targetText: String?
    let romanization: String?
    let english: String
    let partOfSpeech: String?
    let gender: String?
    let plural: String?
    let audioUrl: String?
    let notes: String?
    let exampleSentence: String?
    let conjugationData: ConjugationData?

    var displayText: String {
        targetText ?? greek ?? ""
    }
}

struct ConjugationData: Codable {
    let present: [String: String]?
    let past: [String: String]?
    let future: [String: String]?
}

struct VocabularyItem: Codable, Identifiable {
    let id: String
    let lexeme: Lexeme
    let strengthLevel: Int
    let isLearned: Bool
    let totalExposures: Int
    let correctCount: Int
    let lastPracticed: Date?
    let nextReview: Date?
    let halfLife: Double?

    var strengthPercentage: Double {
        return Double(strengthLevel) / 5.0
    }

    var strengthColor: String {
        switch strengthLevel {
        case 0: return "gray"
        case 1: return "red"
        case 2: return "orange"
        case 3: return "yellow"
        case 4: return "green"
        case 5: return "blue"
        default: return "gray"
        }
    }
}

struct Sentence: Codable, Identifiable {
    let id: String
    let languageCode: String?
    let level: String
    let greek: String?
    let targetText: String?
    let romanization: String?
    let english: String
    let audioUrl: String?
    let wordBreakdown: [WordBreakdown]?
}

struct WordBreakdown: Codable {
    let word: String
    let translation: String
    let partOfSpeech: String?
}

struct AlphabetLetter: Codable, Identifiable {
    let id: String
    let languageCode: String
    let letter: String
    let name: String
    let romanization: String
    let pronunciation: String
    let audioUrl: String?
    let orderIndex: Int
    let examples: [String]?
}
