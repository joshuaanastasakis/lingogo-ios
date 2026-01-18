//
//  TypingExercise.swift
//  Lingogo
//

import SwiftUI

struct TypingExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @State private var userInput = ""
    @State private var hasAnswered = false
    @State private var isCorrect = false
    @FocusState private var isInputFocused: Bool

    var correctAnswer: String {
        exercise.content.correctAnswer ?? ""
    }

    var body: some View {
        VStack(spacing: 24) {
            // Question
            VStack(spacing: 8) {
                Text("Type the translation")
                    .font(.headline)
                    .foregroundColor(.secondary)

                Text(exercise.content.question ?? "")
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                if let hint = exercise.content.hint {
                    Text(hint)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            // Input field
            VStack(spacing: 8) {
                TextField("Type your answer...", text: $userInput)
                    .font(.title3)
                    .textFieldStyle(.roundedBorder)
                    .focused($isInputFocused)
                    .disabled(hasAnswered)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)

                if hasAnswered {
                    HStack {
                        if isCorrect {
                            Label("Correct!", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            VStack(alignment: .leading, spacing: 4) {
                                Label("Incorrect", systemImage: "xmark.circle.fill")
                                    .foregroundColor(.red)
                                Text("Correct answer: \(correctAnswer)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        Spacer()
                    }
                }
            }
            .padding()
            .background(hasAnswered ? (isCorrect ? Color.green.opacity(0.1) : Color.red.opacity(0.1)) : Color(.systemGray6))
            .cornerRadius(12)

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
        let normalizedAnswer = correctAnswer.lowercased()
        isCorrect = normalizedInput == normalizedAnswer
        hasAnswered = true
    }
}

#Preview {
    TypingExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .typing,
            orderIndex: 1,
            content: ExerciseContent(
                question: "Hello",
                correctAnswer: "Γεια σου",
                hint: "Informal greeting"
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
