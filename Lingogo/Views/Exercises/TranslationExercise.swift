//
//  TranslationExercise.swift
//  Lingogo
//

import SwiftUI

struct TranslationExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @State private var userInput = ""
    @State private var hasAnswered = false
    @State private var isCorrect = false
    @FocusState private var isInputFocused: Bool
    @StateObject private var audioService = AudioService.shared

    var correctAnswer: String {
        exercise.content.correctAnswer ?? ""
    }

    var acceptedAnswers: [String] {
        var answers = [correctAnswer]
        if let alternatives = exercise.content.alternatives {
            answers.append(contentsOf: alternatives)
        }
        return answers
    }

    var body: some View {
        VStack(spacing: 24) {
            // Instructions
            Text("Translate this sentence")
                .font(.headline)
                .foregroundColor(.secondary)

            // Source sentence
            VStack(spacing: 12) {
                Text(exercise.content.question ?? "")
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                // Audio button
                Button {
                    audioService.speak(
                        text: exercise.content.question ?? "",
                        language: exercise.content.sourceLanguage ?? "el"
                    )
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)

            // Translation input
            VStack(alignment: .leading, spacing: 8) {
                Text("Your translation:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                TextEditor(text: $userInput)
                    .frame(height: 100)
                    .padding(8)
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                hasAnswered ?
                                (isCorrect ? Color.green : Color.red) :
                                Color.gray.opacity(0.3),
                                lineWidth: 1
                            )
                    )
                    .focused($isInputFocused)
                    .disabled(hasAnswered)

                if hasAnswered {
                    if isCorrect {
                        Label("Correct!", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    } else {
                        VStack(alignment: .leading, spacing: 4) {
                            Label("Not quite right", systemImage: "xmark.circle.fill")
                                .foregroundColor(.red)
                            Text("Accepted answer: \(correctAnswer)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            Spacer()

            // Check button
            Button {
                if hasAnswered {
                    onAnswer(isCorrect)
                } else {
                    checkAnswer()
                }
            } label: {
                Text(hasAnswered ? "Continue" : "Check")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(userInput.isEmpty ? Color.gray : Color.green)
                    .cornerRadius(12)
            }
            .disabled(userInput.isEmpty)
        }
        .onAppear {
            isInputFocused = true
        }
    }

    private func checkAnswer() {
        isInputFocused = false
        let normalizedInput = userInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        isCorrect = acceptedAnswers.contains { $0.lowercased() == normalizedInput }
        hasAnswered = true
    }
}

#Preview {
    TranslationExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .translation,
            orderIndex: 1,
            content: ExerciseContent(
                question: "Καλημέρα! Τι κάνεις;",
                correctAnswer: "Good morning! How are you?",
                alternatives: ["Good morning! How are you doing?"],
                sourceLanguage: "el"
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
