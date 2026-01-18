//
//  UserStatsManager.swift
//  Lingogo
//

import Foundation

@MainActor
class UserStatsManager: ObservableObject {
    static let shared = UserStatsManager()

    @Published var stats: UserStats?
    @Published var achievements: [Achievement] = []
    @Published var dailyActivity: [DailyActivity] = []
    @Published var isLoading = false
    @Published var error: String?

    private init() {}

    func fetchStats() async {
        isLoading = true
        error = nil

        do {
            stats = try await APIClient.shared.get("/user/stats")
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func fetchAchievements() async {
        do {
            achievements = try await APIClient.shared.get("/achievements")
        } catch {
            self.error = error.localizedDescription
        }
    }

    func fetchAnalytics() async {
        do {
            struct AnalyticsResponse: Decodable {
                let dailyActivity: [DailyActivity]
                let weeklyProgress: [WeeklyProgress]
                let exerciseAccuracy: [ExerciseAccuracy]
            }

            let response: AnalyticsResponse = try await APIClient.shared.get("/user/analytics")
            self.dailyActivity = response.dailyActivity
        } catch {
            self.error = error.localizedDescription
        }
    }

    func completeLesson(lessonId: String, score: Int, isPerfect: Bool) async throws {
        struct CompleteRequest: Encodable {
            let lessonId: String
            let score: Int
            let isPerfect: Bool
        }

        struct CompleteResponse: Decodable {
            let xpEarned: Int
            let gemsEarned: Int
            let newStreak: Int
            let achievementsUnlocked: [Achievement]
        }

        let response: CompleteResponse = try await APIClient.shared.post(
            "/lessons/\(lessonId)/complete",
            body: CompleteRequest(lessonId: lessonId, score: score, isPerfect: isPerfect)
        )

        // Refresh stats
        await fetchStats()

        // Handle achievements
        if !response.achievementsUnlocked.isEmpty {
            // Could show achievement notification
        }
    }

    func loseHeart() async throws {
        struct StatsUpdate: Encodable {
            let action: String
        }

        let _: UserStats = try await APIClient.shared.post(
            "/user/stats",
            body: StatsUpdate(action: "loseHeart")
        )

        await fetchStats()
    }

    func restoreHearts() async throws {
        struct StatsUpdate: Encodable {
            let action: String
        }

        let _: UserStats = try await APIClient.shared.post(
            "/user/stats",
            body: StatsUpdate(action: "restoreHearts")
        )

        await fetchStats()
    }

    func spendGems(amount: Int) async throws {
        struct GemRequest: Encodable {
            let action: String
            let amount: Int
        }

        let _: UserStats = try await APIClient.shared.post(
            "/user/stats",
            body: GemRequest(action: "spendGems", amount: amount)
        )

        await fetchStats()
    }
}

struct WeeklyProgress: Decodable {
    let weekStart: Date
    let xpEarned: Int
    let lessonsCompleted: Int
}

struct ExerciseAccuracy: Decodable {
    let exerciseType: String
    let attempts: Int
    let correct: Int
    let accuracy: Double
}
