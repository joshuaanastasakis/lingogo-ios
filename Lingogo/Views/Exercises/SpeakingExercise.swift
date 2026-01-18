//
//  SpeakingExercise.swift
//  Lingogo
//

import SwiftUI
import AVFoundation

struct SpeakingExercise: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void

    @StateObject private var audioService = AudioService.shared
    @State private var isRecording = false
    @State private var hasRecorded = false
    @State private var hasAnswered = false
    @State private var transcription = ""
    @State private var score: Double = 0
    @State private var feedback = ""

    var targetText: String {
        exercise.content.targetText ?? ""
    }

    var body: some View {
        VStack(spacing: 24) {
            // Instructions
            Text("Speak this phrase")
                .font(.headline)
                .foregroundColor(.secondary)

            // Target phrase
            VStack(spacing: 16) {
                Text(targetText)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                if let romanization = exercise.content.romanization {
                    Text(romanization)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }

                // Listen button
                Button {
                    audioService.speak(
                        text: targetText,
                        language: exercise.content.targetLanguage ?? "el"
                    )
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
            .cornerRadius(12)

            // Recording button
            VStack(spacing: 16) {
                Button {
                    toggleRecording()
                } label: {
                    ZStack {
                        Circle()
                            .fill(isRecording ? Color.red : Color.green)
                            .frame(width: 80, height: 80)

                        Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }

                Text(isRecording ? "Tap to stop" : "Tap to speak")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                if isRecording {
                    // Recording indicator
                    HStack(spacing: 4) {
                        ForEach(0..<5, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.red)
                                .frame(width: 4, height: CGFloat.random(in: 10...30))
                        }
                    }
                    .animation(.easeInOut(duration: 0.3).repeatForever(), value: isRecording)
                }
            }

            // Results
            if hasRecorded && hasAnswered {
                VStack(spacing: 12) {
                    // Score
                    HStack {
                        Text("Pronunciation Score")
                        Spacer()
                        Text("\(Int(score * 100))%")
                            .fontWeight(.bold)
                            .foregroundColor(score >= 0.7 ? .green : (score >= 0.5 ? .orange : .red))
                    }

                    // Transcription
                    if !transcription.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("We heard:")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(transcription)
                                .font(.body)
                        }
                    }

                    // Feedback
                    if !feedback.isEmpty {
                        Text(feedback)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(score >= 0.7 ? Color.green.opacity(0.1) : Color.orange.opacity(0.1))
                .cornerRadius(12)
            }

            Spacer()

            // Continue button
            if hasRecorded {
                Button {
                    onAnswer(score >= 0.7)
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
    }

    private func toggleRecording() {
        if isRecording {
            audioService.stopRecording()
            processRecording()
        } else {
            audioService.startRecording()
        }
        isRecording.toggle()
    }

    private func processRecording() {
        hasRecorded = true

        // Get transcription and evaluate
        Task {
            if let text = await audioService.getTranscription(language: exercise.content.targetLanguage ?? "el") {
                transcription = text

                // Simple similarity check
                let similarity = calculateSimilarity(transcription, targetText)
                score = similarity

                if similarity >= 0.9 {
                    feedback = "Excellent pronunciation!"
                } else if similarity >= 0.7 {
                    feedback = "Good job! Keep practicing."
                } else if similarity >= 0.5 {
                    feedback = "Getting there! Try again."
                } else {
                    feedback = "Keep practicing, you'll get it!"
                }
            } else {
                transcription = ""
                score = 0.5 // Give partial credit if transcription fails
                feedback = "Couldn't evaluate, but nice try!"
            }

            hasAnswered = true
        }
    }

    private func calculateSimilarity(_ s1: String, _ s2: String) -> Double {
        let str1 = s1.lowercased()
        let str2 = s2.lowercased()

        if str1 == str2 { return 1.0 }

        let len1 = str1.count
        let len2 = str2.count

        if len1 == 0 || len2 == 0 { return 0 }

        // Simple character overlap similarity
        let set1 = Set(str1)
        let set2 = Set(str2)
        let intersection = set1.intersection(set2)
        let union = set1.union(set2)

        return Double(intersection.count) / Double(union.count)
    }
}

#Preview {
    SpeakingExercise(
        exercise: Exercise(
            id: "1",
            lessonId: "1",
            type: .speaking,
            orderIndex: 1,
            content: ExerciseContent(
                targetText: "Καλημέρα",
                romanization: "Kaliméra",
                targetLanguage: "el"
            )
        ),
        onAnswer: { _ in }
    )
    .padding()
}
