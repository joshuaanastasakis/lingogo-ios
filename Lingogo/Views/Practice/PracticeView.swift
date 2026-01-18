//
//  PracticeView.swift
//  Lingogo
//

import SwiftUI

struct PracticeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @State private var practiceItems: [PracticeItem] = []
    @State private var currentIndex = 0
    @State private var isLoading = true
    @State private var showResults = false
    @State private var correctCount = 0
    @State private var totalAttempts = 0

    var body: some View {
        NavigationStack {
            VStack {
                if isLoading {
                    ProgressView("Loading practice items...")
                } else if practiceItems.isEmpty {
                    emptyState
                } else if showResults {
                    resultsView
                } else {
                    practiceSession
                }
            }
            .navigationTitle("Practice")
            .task {
                await loadPracticeItems()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)

            Text("You're all caught up!")
                .font(.title2.bold())

            Text("No words need review right now.\nComplete more lessons to learn new vocabulary.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            NavigationLink(destination: LearnView()) {
                Text("Go to Lessons")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(12)
            }
        }
        .padding()
    }

    private var practiceSession: some View {
        VStack(spacing: 24) {
            // Progress
            VStack(spacing: 8) {
                ProgressView(value: Double(currentIndex), total: Double(practiceItems.count))
                    .tint(.green)

                Text("\(currentIndex + 1) of \(practiceItems.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)

            Spacer()

            // Current card
            if currentIndex < practiceItems.count {
                ReviewCard(
                    item: practiceItems[currentIndex],
                    onAnswer: handleAnswer
                )
            }

            Spacer()
        }
        .padding()
    }

    private var resultsView: some View {
        VStack(spacing: 32) {
            Image(systemName: "star.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.yellow)

            Text("Practice Complete!")
                .font(.title.bold())

            VStack(spacing: 12) {
                HStack {
                    Text("Correct")
                    Spacer()
                    Text("\(correctCount)/\(totalAttempts)")
                        .fontWeight(.semibold)
                }

                HStack {
                    Text("Accuracy")
                    Spacer()
                    Text("\(Int(Double(correctCount) / Double(max(totalAttempts, 1)) * 100))%")
                        .fontWeight(.semibold)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)

            Button {
                Task {
                    await loadPracticeItems()
                    currentIndex = 0
                    correctCount = 0
                    totalAttempts = 0
                    showResults = false
                }
            } label: {
                Text("Practice More")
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
        totalAttempts += 1
        if isCorrect {
            correctCount += 1
        }

        // Update progress in background
        Task {
            let item = practiceItems[currentIndex]
            try? await VocabularyService.shared.updateProgress(
                lexemeId: item.lexeme.id,
                isCorrect: isCorrect,
                responseTimeMs: 3000 // Approximate
            )
        }

        // Move to next
        if currentIndex < practiceItems.count - 1 {
            withAnimation {
                currentIndex += 1
            }
        } else {
            withAnimation {
                showResults = true
            }
        }
    }

    private func loadPracticeItems() async {
        isLoading = true

        guard let language = languageManager.selectedLanguage else {
            isLoading = false
            return
        }

        do {
            practiceItems = try await VocabularyService.shared.fetchPracticeItems(languageCode: language.code)
        } catch {
            print("Error loading practice items: \(error)")
        }

        isLoading = false
    }
}

struct ReviewCard: View {
    let item: PracticeItem
    let onAnswer: (Bool) -> Void

    @State private var showAnswer = false
    @State private var userInput = ""

    var body: some View {
        VStack(spacing: 24) {
            // Word
            VStack(spacing: 8) {
                Text(item.lexeme.displayText)
                    .font(.largeTitle.bold())

                if let romanization = item.lexeme.romanization {
                    Text(romanization)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }

            // Strength indicator
            HStack(spacing: 4) {
                ForEach(0..<5) { index in
                    Circle()
                        .fill(index < item.strengthLevel ? Color.green : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }

            if showAnswer {
                // Show answer
                VStack(spacing: 8) {
                    Text(item.lexeme.english)
                        .font(.title2)
                        .foregroundColor(.primary)

                    HStack(spacing: 20) {
                        Button {
                            onAnswer(false)
                            showAnswer = false
                        } label: {
                            Label("Forgot", systemImage: "xmark.circle.fill")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(12)
                        }

                        Button {
                            onAnswer(true)
                            showAnswer = false
                        } label: {
                            Label("Got it!", systemImage: "checkmark.circle.fill")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(12)
                        }
                    }
                }
            } else {
                // Show question
                Button {
                    withAnimation {
                        showAnswer = true
                    }
                } label: {
                    Text("Show Answer")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
            }
        }
        .padding(24)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    PracticeView()
        .environmentObject(LanguageManager.shared)
}
