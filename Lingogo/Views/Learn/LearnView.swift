//
//  LearnView.swift
//  Lingogo
//

import SwiftUI

struct LearnView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var userStatsManager: UserStatsManager
    @State private var selectedTab = 0
    @State private var courses: [Course] = []
    @State private var vocabulary: [VocabularyItem] = []
    @State private var isLoading = true
    @State private var error: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Stats bar
                statsBar

                // Tab selector
                tabSelector

                // Content
                TabView(selection: $selectedTab) {
                    lessonsTab
                        .tag(0)

                    vocabularyTab
                        .tag(1)

                    conversationTab
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .navigationTitle("Learn")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    languageSelector
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    gemsDisplay
                }
            }
            .task {
                await loadData()
            }
            .onChange(of: languageManager.selectedLanguage) { _, _ in
                Task {
                    await loadData()
                }
            }
        }
    }

    private var statsBar: some View {
        HStack(spacing: 24) {
            if let stats = userStatsManager.stats {
                // Streak
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("\(stats.currentStreak)")
                        .fontWeight(.semibold)
                }

                // Hearts
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                    Text("\(stats.hearts)")
                        .fontWeight(.semibold)
                }

                // XP
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text("\(stats.totalXp)")
                        .fontWeight(.semibold)
                }
            }
        }
        .font(.subheadline)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
    }

    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(["Lessons", "Vocabulary", "Conversation"].indices, id: \.self) { index in
                Button {
                    withAnimation {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: 8) {
                        Text(["Lessons", "Vocabulary", "Conversation"][index])
                            .fontWeight(selectedTab == index ? .semibold : .regular)
                            .foregroundColor(selectedTab == index ? .green : .secondary)

                        Rectangle()
                            .fill(selectedTab == index ? Color.green : Color.clear)
                            .frame(height: 2)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
    }

    private var lessonsTab: some View {
        ScrollView {
            if isLoading {
                ProgressView()
                    .padding(.top, 100)
            } else if let error = error {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text(error)
                        .foregroundColor(.secondary)
                    Button("Retry") {
                        Task { await loadData() }
                    }
                }
                .padding(.top, 100)
            } else {
                LazyVStack(spacing: 24) {
                    ForEach(courses) { course in
                        CourseCard(course: course)
                    }
                }
                .padding()
            }
        }
    }

    private var vocabularyTab: some View {
        ScrollView {
            if vocabulary.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "book.closed")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No vocabulary yet")
                        .font(.headline)
                    Text("Complete lessons to learn new words")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 100)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(vocabulary) { item in
                        VocabularyRow(item: item)
                    }
                }
                .padding()
            }
        }
    }

    private var conversationTab: some View {
        ConversationListView()
    }

    private var languageSelector: some View {
        Menu {
            ForEach(languageManager.availableLanguages) { language in
                Button {
                    languageManager.selectLanguage(language)
                } label: {
                    HStack {
                        Text(language.flagEmoji)
                        Text(language.name)
                        if languageManager.selectedLanguage?.code == language.code {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(languageManager.selectedLanguage?.flagEmoji ?? "🌐")
                    .font(.title2)
                Image(systemName: "chevron.down")
                    .font(.caption)
            }
        }
    }

    private var gemsDisplay: some View {
        HStack(spacing: 4) {
            Image(systemName: "diamond.fill")
                .foregroundColor(.cyan)
            Text("\(userStatsManager.stats?.gems ?? 0)")
                .fontWeight(.semibold)
        }
    }

    private func loadData() async {
        isLoading = true
        error = nil

        guard let language = languageManager.selectedLanguage else {
            isLoading = false
            return
        }

        do {
            async let coursesTask = CourseService.shared.fetchCourses(languageCode: language.code)
            async let vocabTask = VocabularyService.shared.fetchVocabulary(languageCode: language.code)

            courses = try await coursesTask
            vocabulary = try await vocabTask
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }
}

#Preview {
    LearnView()
        .environmentObject(LanguageManager.shared)
        .environmentObject(UserStatsManager.shared)
}
