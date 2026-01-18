//
//  CourseService.swift
//  Lingogo
//

import Foundation

class CourseService {
    static let shared = CourseService()

    private init() {}

    func fetchCourses(languageCode: String) async throws -> [Course] {
        let queryItems = [URLQueryItem(name: "language", value: languageCode)]
        return try await APIClient.shared.get("/courses", queryItems: queryItems)
    }

    func fetchLesson(lessonId: String) async throws -> LessonDetail {
        return try await APIClient.shared.get("/lessons/\(lessonId)")
    }

    func submitExerciseResult(result: ExerciseResult) async throws {
        struct ProgressRequest: Encodable {
            let exerciseId: String
            let isCorrect: Bool
            let userAnswer: String
            let responseTimeMs: Int
            let lexemeId: String?
        }

        let _: SuccessResponse = try await APIClient.shared.post(
            "/progress",
            body: ProgressRequest(
                exerciseId: result.exerciseId,
                isCorrect: result.isCorrect,
                userAnswer: result.userAnswer,
                responseTimeMs: result.responseTimeMs,
                lexemeId: result.lexemeId
            )
        )
    }

    func completeLesson(lessonId: String, score: Int, isPerfect: Bool, xpEarned: Int) async throws -> LessonCompleteResponse {
        struct CompleteRequest: Encodable {
            let score: Int
            let isPerfect: Bool
            let xpEarned: Int
        }

        return try await APIClient.shared.post(
            "/lessons/\(lessonId)/complete",
            body: CompleteRequest(score: score, isPerfect: isPerfect, xpEarned: xpEarned)
        )
    }
}

struct LessonCompleteResponse: Decodable {
    let xpEarned: Int
    let gemsEarned: Int
    let streakDays: Int
    let achievementsUnlocked: [Achievement]?
    let levelUp: Bool?
}
