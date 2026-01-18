//
//  Course.swift
//  Lingogo
//

import Foundation

struct Course: Codable, Identifiable {
    let id: String
    let languageCode: String?
    let level: String
    let title: String
    let description: String
    let orderIndex: Int
    let isActive: Bool
    let iconName: String?
    let totalXp: Int
    let units: [Unit]?

    var levelColor: String {
        switch level {
        case "A1": return "green"
        case "A2": return "blue"
        case "B1": return "purple"
        case "B2": return "orange"
        case "C1": return "red"
        case "C2": return "pink"
        default: return "gray"
        }
    }
}

struct Unit: Codable, Identifiable {
    let id: String
    let courseId: String
    let languageCode: String?
    let title: String
    let description: String
    let orderIndex: Int
    let isCheckpoint: Bool
    let guidebookContent: GuidebookContent?
    let lessons: [Lesson]?
    let progress: UnitProgress?
}

struct GuidebookContent: Codable {
    let title: String?
    let sections: [GuidebookSection]?
}

struct GuidebookSection: Codable {
    let heading: String
    let content: String
}

struct UnitProgress: Codable {
    let crownLevel: Int
    let isCompleted: Bool
    let lessonsCompleted: Int
    let totalLessons: Int

    var progressPercentage: Double {
        guard totalLessons > 0 else { return 0 }
        return Double(lessonsCompleted) / Double(totalLessons)
    }
}

struct Lesson: Codable, Identifiable {
    let id: String
    let unitId: String
    let languageCode: String?
    let title: String
    let orderIndex: Int
    let xpReward: Int
    let estimatedMinutes: Int?
    let exerciseCount: Int
    let progress: LessonProgress?
}

struct LessonProgress: Codable {
    let isCompleted: Bool
    let bestScore: Int?
    let attempts: Int
    let xpEarned: Int
    let isPerfect: Bool
    let lastAttemptAt: Date?
}

struct LessonDetail: Codable {
    let lesson: Lesson
    let exercises: [Exercise]
    let lexemes: [Lexeme]?
}
