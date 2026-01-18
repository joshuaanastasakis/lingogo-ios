//
//  MultipleChoiceExercise.swift
//  Lingogo
//

import SwiftUI

struct MultipleChoiceExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @State private var selectedOption: String?
    @State private var hasAnswered = false
    @StateObject private var audioService = AudioService.shared

    var options: [String] {
        exercise.content.options ?? []
    }

    var correctAnswer: String {
        exercise.content.correctAnswer ?? ""
    }

    var body: some View {
        VStack(spacing: 24) {
            // Question
            VStack(spacing: 8) {
                Text("Choose the correct answer")
                    .font(.headline)
                    .foregroundColor(.secondary)

                Text(exercise.content.question ?? "")
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                // Audio button if available
                if let audioUrl = exercise.content.audioUrl {
                    Button {
                        audioService.playAudio(from: audioUrl)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.title)
                            .foregroundColor(.blue)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
            }

            // Options
            VStack(spacing: 12) {
                ForEach(options, id: \.self) { option in
                    OptionButton(
                        text: option,
                        isSelected: selectedOption == option,
                        isCorrect: hasAnswered ? option == correctAnswer : nil,
                        isWrong: hasAnswered && selectedOption == option && option != correctAnswer
                    ) {
                        if !hasAnswered {
                            selectedOption = option
                        }
                    }
                }
            }

            Spacer()

            // Check button
            Button {
                checkAnswer()
            } label: {
                Text(hasAnswered ? "Continue" : "Check")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(selectedOption == nil ? Color.gray : Color.green)
                    .cornerRadius(12)
            }
            .disabled(selectedOption == nil)
        }
    }

    private func checkAnswer() {
        if hasAnswered {
            onAnswer(selectedOption == correctAnswer)
        } else {
            hasAnswered = true
        }
    }
}

struct OptionButton: View {
    let text: String
    let isSelected: Bool
    let isCorrect: Bool?
    let isWrong: Bool
    let action: () -> Void

    var backgroundColor: Color {
        if isWrong {
            return Color.red.opacity(0.2)
        }
        if isCorrect == true {
            return Color.green.opacity(0.2)
        }
        if isSelected {
            return Color.blue.opacity(0.2)
        }
        return Color(.systemGray6)
    }

    var borderColor: Color {
        if isWrong {
            return .red
        }
        if isCorrect == true {
            return .green
        }
        if isSelected {
            return .blue
        }
        return .clear
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .foregroundColor(.primary)

                Spacer()

                if isWrong {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                } else if isCorrect == true {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            .padding()
            .background(backgroundColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MultipleChoiceExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .multipleChoice,
            orderIndex: 1,
            content: ExerciseContent(
                question: "What does 'Γεια σου' mean?",
                options: ["Hello", "Goodbye", "Thank you", "Please"],
                correctAnswer: "Hello"
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
