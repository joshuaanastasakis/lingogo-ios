//
//  AlphabetExercise.swift
//  Lingogo
//

import SwiftUI

struct AlphabetExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @StateObject private var audioService = AudioService.shared
    @State private var selectedOption: String?
    @State private var hasAnswered = false
    @State private var drawnPath = Path()
    @State private var isDrawing = false

    var letter: AlphabetLetter? {
        exercise.content.letter
    }

    var options: [String] {
        exercise.content.options ?? []
    }

    var correctAnswer: String {
        exercise.content.correctAnswer ?? ""
    }

    var exerciseMode: String {
        exercise.content.mode ?? "recognition"
    }

    var body: some View {
        VStack(spacing: 24) {
            switch exerciseMode {
            case "recognition":
                recognitionMode
            case "pronunciation":
                pronunciationMode
            case "writing":
                writingMode
            default:
                recognitionMode
            }

            Spacer()

            // Check/Continue button
            if exerciseMode != "writing" || hasAnswered {
                Button {
                    if hasAnswered {
                        onAnswer(selectedOption == correctAnswer || exerciseMode == "writing")
                    } else {
                        hasAnswered = true
                    }
                } label: {
                    Text(hasAnswered ? "Continue" : "Check")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            (exerciseMode == "writing" || selectedOption != nil) ?
                            Color.green : Color.gray
                        )
                        .cornerRadius(12)
                }
                .disabled(exerciseMode != "writing" && selectedOption == nil)
            }
        }
    }

    private var recognitionMode: some View {
        VStack(spacing: 24) {
            Text("Which letter is this?")
                .font(.headline)
                .foregroundColor(.secondary)

            // Display letter
            VStack(spacing: 8) {
                Text(letter?.character ?? "")
                    .font(.system(size: 100, weight: .bold))

                Button {
                    if let char = letter?.character {
                        audioService.speak(text: char, language: "el")
                    }
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)

            // Options grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(options, id: \.self) { option in
                    AlphabetOptionButton(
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
        }
    }

    private var pronunciationMode: some View {
        VStack(spacing: 24) {
            Text("How is this letter pronounced?")
                .font(.headline)
                .foregroundColor(.secondary)

            // Display letter with info
            VStack(spacing: 16) {
                Text(letter?.character ?? "")
                    .font(.system(size: 80, weight: .bold))

                Text(letter?.name ?? "")
                    .font(.title3)
                    .foregroundColor(.secondary)

                Button {
                    if let char = letter?.character {
                        audioService.speak(text: char, language: "el")
                    }
                } label: {
                    Label("Listen", systemImage: "speaker.wave.2.fill")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(20)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)

            // Pronunciation options
            VStack(spacing: 12) {
                ForEach(options, id: \.self) { option in
                    AlphabetOptionButton(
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
        }
    }

    private var writingMode: some View {
        VStack(spacing: 24) {
            Text("Trace the letter")
                .font(.headline)
                .foregroundColor(.secondary)

            // Target letter
            Text(letter?.character ?? "")
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(.secondary)

            // Drawing canvas
            ZStack {
                // Guide letter (faded)
                Text(letter?.character ?? "")
                    .font(.system(size: 150, weight: .bold))
                    .foregroundColor(.gray.opacity(0.2))

                // User's drawing
                drawnPath
                    .stroke(Color.blue, lineWidth: 5)

                // Capture drawing
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                if !isDrawing {
                                    drawnPath.move(to: value.location)
                                    isDrawing = true
                                } else {
                                    drawnPath.addLine(to: value.location)
                                }
                            }
                            .onEnded { _ in
                                isDrawing = false
                            }
                    )
            }
            .frame(width: 200, height: 200)
            .background(Color(.systemGray6))
            .cornerRadius(16)

            // Clear and submit buttons
            HStack(spacing: 16) {
                Button {
                    drawnPath = Path()
                } label: {
                    Label("Clear", systemImage: "arrow.counterclockwise")
                        .foregroundColor(.red)
                }

                Button {
                    hasAnswered = true
                } label: {
                    Label("Done", systemImage: "checkmark")
                        .foregroundColor(.green)
                }
            }
        }
    }
}

struct AlphabetOptionButton: View {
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
            Text(text)
                .font(.headline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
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
    AlphabetExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .alphabet,
            orderIndex: 1,
            content: ExerciseContent(
                mode: "recognition",
                letter: AlphabetLetter(
                    id: "1",
                    languageCode: "el",
                    character: "Α",
                    name: "Alpha",
                    pronunciation: "a",
                    orderIndex: 1
                ),
                options: ["Alpha", "Beta", "Gamma", "Delta"],
                correctAnswer: "Alpha"
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
