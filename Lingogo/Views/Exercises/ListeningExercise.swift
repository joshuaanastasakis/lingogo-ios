//
//  ListeningExercise.swift
//  Lingogo
//

import SwiftUI

struct ListeningExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @StateObject private var audioService = AudioService.shared
    @State private var selectedOption: String?
    @State private var hasAnswered = false
    @State private var playCount = 0

    var options: [String] {
        exercise.content.options ?? []
    }

    var correctAnswer: String {
        exercise.content.correctAnswer ?? ""
    }

    var audioText: String {
        exercise.content.audioText ?? exercise.content.question ?? ""
    }

    var body: some View {
        VStack(spacing: 24) {
            // Instructions
            Text("What do you hear?")
                .font(.headline)
                .foregroundColor(.secondary)

            // Audio player
            VStack(spacing: 16) {
                Button {
                    playAudio()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.1))
                            .frame(width: 100, height: 100)

                        Image(systemName: audioService.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.blue)
                    }
                }

                Text(playCount > 0 ? "Tap to listen again" : "Tap to play")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                // Slow button
                Button {
                    playAudioSlow()
                } label: {
                    Label("Play Slowly", systemImage: "tortoise.fill")
                        .font(.caption)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(16)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)

            // Options
            VStack(spacing: 12) {
                ForEach(options, id: \.self) { option in
                    ListeningOptionButton(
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
                if hasAnswered {
                    onAnswer(selectedOption == correctAnswer)
                } else {
                    hasAnswered = true
                }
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
        .onAppear {
            // Auto-play on appear
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                playAudio()
            }
        }
    }

    private func playAudio() {
        if let audioUrl = exercise.content.audioUrl {
            audioService.playAudio(from: audioUrl)
        } else {
            audioService.speak(
                text: audioText,
                language: exercise.content.targetLanguage ?? "el"
            )
        }
        playCount += 1
    }

    private func playAudioSlow() {
        audioService.speak(
            text: audioText,
            language: exercise.content.targetLanguage ?? "el",
            rate: 0.3
        )
        playCount += 1
    }
}

struct ListeningOptionButton: View {
    let text: String
    let isSelected: Bool
    let isCorrect: Bool?
    let isWrong: Bool
    let action: () -> Void

    var backgroundColor: Color {
        if isWrong { return Color.red.opacity(0.2) }
        if isCorrect == true { return Color.green.opacity(0.2) }
        if isSelected { return Color.blue.opacity(0.2) }
        return Color(.systemGray6)
    }

    var borderColor: Color {
        if isWrong { return .red }
        if isCorrect == true { return .green }
        if isSelected { return .blue }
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
    ListeningExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .listening,
            orderIndex: 1,
            content: ExerciseContent(
                audioText: "Καλησπέρα",
                options: ["Good morning", "Good evening", "Goodbye", "Hello"],
                correctAnswer: "Good evening",
                targetLanguage: "el"
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
