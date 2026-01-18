//
//  OnboardingView.swift
//  Lingogo
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var languageManager: LanguageManager
    @State private var currentStep = 0
    @State private var selectedLanguage: Language?
    @State private var dailyGoal = 10

    let dailyGoalOptions = [5, 10, 15, 20]

    var body: some View {
        VStack(spacing: 0) {
            // Progress indicator
            HStack(spacing: 8) {
                ForEach(0..<3) { index in
                    Capsule()
                        .fill(index <= currentStep ? Color.green : Color.gray.opacity(0.3))
                        .frame(height: 4)
                }
            }
            .padding()

            TabView(selection: $currentStep) {
                // Step 1: Welcome
                welcomeStep
                    .tag(0)

                // Step 2: Choose Language
                languageStep
                    .tag(1)

                // Step 3: Daily Goal
                goalStep
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentStep)
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "globe")
                .font(.system(size: 100))
                .foregroundColor(.green)

            VStack(spacing: 16) {
                Text("Welcome to Lingogo!")
                    .font(.largeTitle.bold())

                Text("Let's personalize your learning experience")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            Button {
                withAnimation {
                    currentStep = 1
                }
            } label: {
                Text("Let's Go!")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
    }

    private var languageStep: some View {
        VStack(spacing: 32) {
            VStack(spacing: 16) {
                Text("What language do you want to learn?")
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                Text("You can change this later")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 40)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(languageManager.availableLanguages) { language in
                        Button {
                            selectedLanguage = language
                        } label: {
                            HStack {
                                Text(language.flagEmoji)
                                    .font(.title)

                                VStack(alignment: .leading) {
                                    Text(language.name)
                                        .font(.headline)
                                    Text(language.nativeName)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                if selectedLanguage?.code == language.code {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.title2)
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedLanguage?.code == language.code ? Color.green.opacity(0.1) : Color.gray.opacity(0.1))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedLanguage?.code == language.code ? Color.green : Color.clear, lineWidth: 2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }

            Spacer()

            Button {
                withAnimation {
                    currentStep = 2
                }
            } label: {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(selectedLanguage != nil ? Color.green : Color.gray)
                    .cornerRadius(12)
            }
            .disabled(selectedLanguage == nil)
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
    }

    private var goalStep: some View {
        VStack(spacing: 32) {
            VStack(spacing: 16) {
                Text("Set your daily goal")
                    .font(.title2.bold())

                Text("How many minutes per day do you want to practice?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 40)

            VStack(spacing: 16) {
                ForEach(dailyGoalOptions, id: \.self) { minutes in
                    Button {
                        dailyGoal = minutes
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("\(minutes) minutes")
                                    .font(.headline)
                                Text(goalDescription(minutes))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            if dailyGoal == minutes {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.title2)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(dailyGoal == minutes ? Color.green.opacity(0.1) : Color.gray.opacity(0.1))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(dailyGoal == minutes ? Color.green : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)

            Spacer()

            Button {
                completeOnboarding()
            } label: {
                Text("Start Learning!")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
    }

    private func goalDescription(_ minutes: Int) -> String {
        switch minutes {
        case 5: return "Casual - A few lessons per day"
        case 10: return "Regular - Build a steady habit"
        case 15: return "Serious - Make real progress"
        case 20: return "Intense - Fast-track your learning"
        default: return ""
        }
    }

    private func completeOnboarding() {
        guard let language = selectedLanguage else { return }

        Task {
            try? await authManager.completeOnboarding(
                dailyGoal: dailyGoal,
                targetLanguage: language.code
            )
            languageManager.selectLanguage(language)
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AuthManager.shared)
        .environmentObject(LanguageManager.shared)
}
