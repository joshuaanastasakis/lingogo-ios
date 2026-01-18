//
//  SentenceBuildingExercise.swift
//  Lingogo
//

import SwiftUI

struct SentenceBuildingExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @State private var selectedWords: [String] = []
    @State private var availableWords: [String] = []
    @State private var hasAnswered = false
    @State private var isCorrect = false

    var correctSentence: String {
        exercise.content.correctAnswer ?? ""
    }

    var body: some View {
        VStack(spacing: 24) {
            // Instructions
            VStack(spacing: 8) {
                Text("Build the sentence")
                    .font(.headline)
                    .foregroundColor(.secondary)

                Text(exercise.content.question ?? "")
                    .font(.title3)
                    .multilineTextAlignment(.center)
            }

            // Answer area
            VStack(spacing: 8) {
                // Built sentence
                FlowLayout(spacing: 8) {
                    ForEach(selectedWords.indices, id: \.self) { index in
                        WordTile(text: selectedWords[index], isSelected: true) {
                            if !hasAnswered {
                                let word = selectedWords.remove(at: index)
                                availableWords.append(word)
                            }
                        }
                    }
                }
                .frame(minHeight: 60)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    hasAnswered ?
                    (isCorrect ? Color.green.opacity(0.1) : Color.red.opacity(0.1)) :
                    Color(.systemGray6)
                )
                .cornerRadius(12)

                if hasAnswered && !isCorrect {
                    Text("Correct: \(correctSentence)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            // Available words
            FlowLayout(spacing: 8) {
                ForEach(availableWords, id: \.self) { word in
                    WordTile(text: word, isSelected: false) {
                        if !hasAnswered {
                            if let index = availableWords.firstIndex(of: word) {
                                availableWords.remove(at: index)
                                selectedWords.append(word)
                            }
                        }
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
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
                    .background(selectedWords.isEmpty ? Color.gray : Color.green)
                    .cornerRadius(12)
            }
            .disabled(selectedWords.isEmpty)
        }
        .onAppear {
            setupExercise()
        }
    }

    private func setupExercise() {
        availableWords = (exercise.content.words ?? []).shuffled()
    }

    private func checkAnswer() {
        let userSentence = selectedWords.joined(separator: " ")
        isCorrect = userSentence.lowercased() == correctSentence.lowercased()
        hasAnswered = true
    }
}

struct WordTile: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.body)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue.opacity(0.2) : Color(.systemBackground))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.blue.opacity(0.5), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        return layoutSize(sizes: sizes, containerWidth: proposal.width ?? .infinity)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        var point = CGPoint(x: bounds.minX, y: bounds.minY)
        var lineHeight: CGFloat = 0

        for (index, subview) in subviews.enumerated() {
            let size = sizes[index]

            if point.x + size.width > bounds.maxX {
                point.x = bounds.minX
                point.y += lineHeight + spacing
                lineHeight = 0
            }

            subview.place(at: point, proposal: .unspecified)
            point.x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }

    private func layoutSize(sizes: [CGSize], containerWidth: CGFloat) -> CGSize {
        var point = CGPoint.zero
        var lineHeight: CGFloat = 0
        var maxWidth: CGFloat = 0

        for size in sizes {
            if point.x + size.width > containerWidth && point.x > 0 {
                point.x = 0
                point.y += lineHeight + spacing
                lineHeight = 0
            }

            point.x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
            maxWidth = max(maxWidth, point.x)
        }

        return CGSize(width: maxWidth, height: point.y + lineHeight)
    }
}

#Preview {
    SentenceBuildingExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .sentenceBuilding,
            orderIndex: 1,
            content: ExerciseContent(
                question: "I want coffee",
                words: ["Θέλω", "καφέ", "ένα"],
                correctAnswer: "Θέλω ένα καφέ"
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
