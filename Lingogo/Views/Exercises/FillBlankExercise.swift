//
//  FillBlankExercise.swift
//  Lingogo
//

import SwiftUI

struct FillBlankExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @State private var selectedWord: String?
    @State private var hasAnswered = false
    @State private var isCorrect = false

    var sentence: String {
        exercise.content.sentence ?? ""
    }

    var correctAnswer: String {
        exercise.content.correctAnswer ?? ""
    }

    var options: [String] {
        exercise.content.options ?? []
    }

    var displaySentence: String {
        if let selected = selectedWord {
            return sentence.replacingOccurrences(of: "___", with: "[\(selected)]")
        }
        return sentence
    }

    var body: some View {
        VStack(spacing: 24) {
            // Instructions
            Text("Fill in the blank")
                .font(.headline)
                .foregroundColor(.secondary)

            // Sentence with blank
            VStack(spacing: 16) {
                Text(displaySentence)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(
                        hasAnswered ?
                        (isCorrect ? Color.green.opacity(0.1) : Color.red.opacity(0.1)) :
                        Color(.systemGray6)
                    )
                    .cornerRadius(12)

                if hasAnswered && !isCorrect {
                    Text("Correct: \(sentence.replacingOccurrences(of: "___", with: correctAnswer))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            // Word options
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(options, id: \.self) { option in
                    WordChip(
                        text: option,
                        isSelected: selectedWord == option,
                        isCorrect: hasAnswered && option == correctAnswer,
                        isWrong: hasAnswered && selectedWord == option && option != correctAnswer,
                        isDisabled: hasAnswered
                    ) {
                        if !hasAnswered {
                            selectedWord = option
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
                    .background(selectedWord == nil ? Color.gray : Color.green)
                    .cornerRadius(12)
            }
            .disabled(selectedWord == nil)
        }
    }

    private func checkAnswer() {
        isCorrect = selectedWord == correctAnswer
        hasAnswered = true
    }
}

struct WordChip: View {
    let text: String
    let isSelected: Bool
    let isCorrect: Bool
    let isWrong: Bool
    let isDisabled: Bool
    let action: () -> Void

    var backgroundColor: Color {
        if isCorrect { return Color.green.opacity(0.2) }
        if isWrong { return Color.red.opacity(0.2) }
        if isSelected { return Color.blue.opacity(0.2) }
        return Color(.systemGray6)
    }

    var borderColor: Color {
        if isCorrect { return .green }
        if isWrong { return .red }
        if isSelected { return .blue }
        return .clear
    }

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.body)
                .foregroundColor(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(backgroundColor)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}

#Preview {
    FillBlankExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .fillBlank,
            orderIndex: 1,
            content: ExerciseContent(
                sentence: "Θέλω ___ καφέ.",
                options: ["ένα", "μια", "ένας", "το"],
                correctAnswer: "ένα"
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
