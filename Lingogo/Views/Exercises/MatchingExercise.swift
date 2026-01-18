//
//  MatchingExercise.swift
//  Lingogo
//

import SwiftUI

struct MatchingExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @State private var leftItems: [String] = []
    @State private var rightItems: [String] = []
    @State private var selectedLeft: String?
    @State private var matches: [String: String] = [:]
    @State private var correctMatches: Set<String> = []
    @State private var wrongMatch: String?
    @State private var hasCompleted = false

    var matchPairs: [(String, String)] {
        exercise.content.matchPairs ?? []
    }

    var body: some View {
        VStack(spacing: 24) {
            // Instructions
            Text("Match the pairs")
                .font(.headline)
                .foregroundColor(.secondary)

            // Matching grid
            HStack(spacing: 16) {
                // Left column
                VStack(spacing: 12) {
                    ForEach(leftItems, id: \.self) { item in
                        MatchButton(
                            text: item,
                            isSelected: selectedLeft == item,
                            isMatched: correctMatches.contains(item),
                            isWrong: wrongMatch == item
                        ) {
                            selectLeft(item)
                        }
                    }
                }

                // Right column
                VStack(spacing: 12) {
                    ForEach(rightItems, id: \.self) { item in
                        MatchButton(
                            text: item,
                            isSelected: false,
                            isMatched: matches.values.contains(item) && correctMatches.contains(matches.first(where: { $0.value == item })?.key ?? ""),
                            isWrong: false
                        ) {
                            selectRight(item)
                        }
                    }
                }
            }

            Spacer()

            // Continue button (only shown when complete)
            if hasCompleted {
                Button {
                    let allCorrect = correctMatches.count == matchPairs.count
                    onAnswer(allCorrect)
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
        }
        .onAppear {
            setupExercise()
        }
    }

    private func setupExercise() {
        leftItems = matchPairs.map(\.0).shuffled()
        rightItems = matchPairs.map(\.1).shuffled()
    }

    private func selectLeft(_ item: String) {
        guard !correctMatches.contains(item) else { return }
        selectedLeft = item
        wrongMatch = nil
    }

    private func selectRight(_ item: String) {
        guard let left = selectedLeft else { return }

        // Check if this is the correct match
        let isCorrect = matchPairs.contains(where: { $0.0 == left && $0.1 == item })

        if isCorrect {
            matches[left] = item
            correctMatches.insert(left)
            selectedLeft = nil

            // Check if all matched
            if correctMatches.count == matchPairs.count {
                hasCompleted = true
            }
        } else {
            wrongMatch = left
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                wrongMatch = nil
                selectedLeft = nil
            }
        }
    }
}

struct MatchButton: View {
    let text: String
    let isSelected: Bool
    let isMatched: Bool
    let isWrong: Bool
    let action: () -> Void

    var backgroundColor: Color {
        if isMatched { return Color.green.opacity(0.2) }
        if isWrong { return Color.red.opacity(0.2) }
        if isSelected { return Color.blue.opacity(0.2) }
        return Color(.systemGray6)
    }

    var borderColor: Color {
        if isMatched { return .green }
        if isWrong { return .red }
        if isSelected { return .blue }
        return .clear
    }

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.body)
                .foregroundColor(isMatched ? .gray : .primary)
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
        .disabled(isMatched)
    }
}

#Preview {
    MatchingExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .matching,
            orderIndex: 1,
            content: ExerciseContent(
                matchPairs: [
                    ("Hello", "Γεια σου"),
                    ("Goodbye", "Αντίο"),
                    ("Thank you", "Ευχαριστώ"),
                    ("Please", "Παρακαλώ")
                ]
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
