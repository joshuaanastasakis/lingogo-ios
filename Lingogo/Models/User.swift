//
//  User.swift
//  Lingogo
//

import Foundation

struct User: Codable, Identifiable {
    let id: String
    let email: String
    let firstName: String?
    let lastName: String?
    let avatarUrl: String?
    let nativeLanguage: String?
    let currentLanguage: String?
    let currentLevel: String?
    let dailyGoalMinutes: Int
    let soundEnabled: Bool
    let notificationsEnabled: Bool
    let themePreference: String
    let lastActiveAt: Date?
    let onboardingCompleted: Bool
    let createdAt: Date

    var displayName: String {
        if let first = firstName, let last = lastName {
            return "\(first) \(last)"
        }
        return firstName ?? email.components(separatedBy: "@").first ?? "User"
    }
}

struct UserStats: Codable {
    let totalXp: Int
    let weeklyXp: Int
    let currentStreak: Int
    let longestStreak: Int
    let hearts: Int
    let maxHearts: Int
    let gems: Int
    let league: String
    let perfectLessons: Int
    let lastHeartLossAt: Date?
    let lastStreakUpdate: Date?

    var heartsDisplay: String {
        "\(hearts)/\(maxHearts)"
    }

    var leagueEmoji: String {
        switch league.lowercased() {
        case "bronze": return "🥉"
        case "silver": return "🥈"
        case "gold": return "🥇"
        case "sapphire": return "💎"
        case "ruby": return "❤️"
        case "emerald": return "💚"
        case "diamond": return "💠"
        default: return "🏆"
        }
    }
}

struct UserSettings: Codable {
    var greekKeyboardEnabled: Bool
    var autoPlayAudio: Bool
    var showRomanization: Bool
    var speechRecognitionEnabled: Bool
    var dailyReminderTime: String?
    var weeklyReportEnabled: Bool
}

struct DailyActivity: Codable, Identifiable {
    let id: String
    let userId: String
    let date: Date
    let xpEarned: Int
    let lessonsCompleted: Int
    let minutesPracticed: Int
    let streakMaintained: Bool
}

struct OnboardingStatus: Codable {
    let completed: Bool
    let dailyGoal: Int?
    let currentLanguage: String?
}
