//
//  LessonView.swift
//  Lingogo
//

import SwiftUI

struct LessonView: View {
    let lessonId: String

    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userStatsManager: UserStatsManager
    @StateObject private var audioService = AudioService.shared

    @State private var lesson: Lesson?
    @State private var exercises: [Exercise] = []
    @State private var currentIndex = 0
    @State private var isLoading = true
    @State private var correctCount = 0
    @State private var heartsUsed = 0
    @State private var showResults = false
    @State private var xpEarned = 0
    @State private var lessonStartTime = Date()

    var progress: Double {
        guard !exercises.isEmpty else { return 0 }
        return Double(currentIndex) / Double(exercises.count)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            lessonHeader

            // Content
            if isLoading {
                Spacer()
                ProgressView("Loading lesson...")
                Spacer()
            } else if showResults {
                resultsView
            } else if currentIndex < exercises.count {
                exerciseView
            }
        }
        .navigationBarBackButtonHidden(true)
        .task {
            await loadLesson()
        }
    }

    private var lessonHeader: some View {
        HStack {
            // Close button
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Progress bar
            ProgressView(value: progress)
                .tint(.green)
                .frame(maxWidth: 200)

            Spacer()

            // Hearts
            HStack(spacing: 4) {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                Text("\(max(0, (userStatsManager.stats?.hearts ?? 5) - heartsUsed))")
                    .fontWeight(.semibold)
            }
        }
        .padding()
    }

    private var exerciseView: some View {
        let exercise = exercises[currentIndex]

        return VStack {
            ScrollView {
                ExerciseContainer(
                    exercise: exercise,
                    onAnswer: handleAnswer
                )
                .padding()
            }
        }
    }

    private var resultsView: some View {
        VStack(spacing: 32) {
            Spacer()

            // Result icon
            Image(systemName: correctCount == exercises.count ? "star.circle.fill" : "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(correctCount == exercises.count ? .yellow : .green)

            // Title
            Text(correctCount == exercises.count ? "Perfect!" : "Lesson Complete!")
                .font(.title.bold())

            // Stats
            VStack(spacing: 16) {
                HStack {
                    Text("Accuracy")
                    Spacer()
                    Text("\(Int(Double(correctCount) / Double(max(exercises.count, 1)) * 100))%")
                        .fontWeight(.semibold)
                }

                HStack {
                    Text("XP Earned")
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text("+\(xpEarned)")
                            .fontWeight(.semibold)
                    }
                }

                if heartsUsed > 0 {
                    HStack {
                        Text("Hearts Used")
                        Spacer()
                        HStack(spacing: 4) {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.red)
                            Text("-\(heartsUsed)")
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)

            Spacer()

            // Continue button
            Button {
                dismiss()
            } label: {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(12)
            }
        }
        .padding()
    }

    private func handleAnswer(isCorrect: Bool) {
        if isCorrect {
            correctCount += 1
            // Play success sound
            audioService.playSound(named: "correct")
        } else {
            heartsUsed += 1
            // Play error sound
            audioService.playSound(named: "incorrect")
        }

        // Small delay before next exercise
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if currentIndex < exercises.count - 1 {
                withAnimation {
                    currentIndex += 1
                }
            } else {
                // Lesson complete
                Task {
                    await completeLesson()
                }
            }
        }
    }

    private func loadLesson() async {
        isLoading = true
        lessonStartTime = Date()

        do {
            lesson = try await CourseService.shared.fetchLesson(lessonId: lessonId)
            exercises = try await CourseService.shared.fetchExercises(lessonId: lessonId)
        } catch {
            print("Error loading lesson: \(error)")
        }

        isLoading = false
    }

    private func completeLesson() async {
        let duration = Int(Date().timeIntervalSince(lessonStartTime))
        let isPerfect = correctCount == exercises.count

        // Calculate XP
        let baseXp = lesson?.xpReward ?? 10
        xpEarned = isPerfect ? baseXp + 5 : baseXp

        do {
            try await CourseService.shared.completeLesson(
                lessonId: lessonId,
                xpEarned: xpEarned,
                accuracy: Double(correctCount) / Double(max(exercises.count, 1)),
                duration: duration,
                isPerfect: isPerfect
            )

            // Refresh user stats
            await userStatsManager.fetchStats()
        } catch {
            print("Error completing lesson: \(error)")
        }

        withAnimation {
            showResults = true
        }
    }
}

struct ExerciseContainer: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    var body: some View {
        switch exercise.type {
        case .multipleChoice:
            MultipleChoiceExercise(exercise: exercise, onAnswer: onAnswer)
        case .typing:
            TypingExercise(exercise: exercise, onAnswer: onAnswer)
        case .matching:
            MatchingExercise(exercise: exercise, onAnswer: onAnswer)
        case .fillBlank:
            FillBlankExercise(exercise: exercise, onAnswer: onAnswer)
        case .sentenceBuilding:
            SentenceBuildingExercise(exercise: exercise, onAnswer: onAnswer)
        case .translation:
            TranslationExercise(exercise: exercise, onAnswer: onAnswer)
        case .speaking:
            SpeakingExercise(exercise: exercise, onAnswer: onAnswer)
        case .listening:
            ListeningExercise(exercise: exercise, onAnswer: onAnswer)
        case .alphabet:
            AlphabetExercise(exercise: exercise, onAnswer: onAnswer)
        }
    }
}

#Preview {
    NavigationStack {
        LessonView(lessonId: "1")
            .environmentObject(UserStatsManager.shared)
    }
}
