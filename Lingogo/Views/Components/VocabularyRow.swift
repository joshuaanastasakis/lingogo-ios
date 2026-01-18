//
//  VocabularyRow.swift
//  Lingogo
//

import SwiftUI

struct VocabularyRow: View {
    let item: VocabularyItem
    @StateObject private var audioService = AudioService.shared

    var body: some View {
        HStack(spacing: 12) {
            // Strength indicator
            VStack(spacing: 2) {
                ForEach(0..<5) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(index < item.strengthLevel ? strengthColor : Color.gray.opacity(0.3))
                        .frame(width: 4, height: 8)
                }
            }
            .rotationEffect(.degrees(180))

            // Word content
            VStack(alignment: .leading, spacing: 4) {
                Text(item.lexeme.displayText)
                    .font(.headline)

                if let romanization = item.lexeme.romanization {
                    Text(romanization)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Text(item.lexeme.english)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Audio button
            Button {
                audioService.speak(text: item.lexeme.displayText, language: item.lexeme.languageCode ?? "el")
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .foregroundColor(.blue)
            }

            // Part of speech badge
            if let pos = item.lexeme.partOfSpeech {
                Text(pos)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(4)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private var strengthColor: Color {
        switch item.strengthLevel {
        case 0: return .gray
        case 1: return .red
        case 2: return .orange
        case 3: return .yellow
        case 4: return .green
        case 5: return .blue
        default: return .gray
        }
    }
}

#Preview {
    VocabularyRow(item: VocabularyItem(
        id: "1",
        lexeme: Lexeme(
            id: "1",
            languageCode: "el",
            level: "A1",
            greek: "Γεια σας",
            targetText: "Γεια σας",
            romanization: "Yia sas",
            english: "Hello (formal)",
            partOfSpeech: "phrase",
            gender: nil,
            plural: nil,
            audioUrl: nil,
            notes: nil,
            exampleSentence: nil,
            conjugationData: nil
        ),
        strengthLevel: 3,
        isLearned: true,
        totalExposures: 10,
        correctCount: 8,
        lastPracticed: Date(),
        nextReview: Date(),
        halfLife: 7.0
    ))
    .padding()
}
