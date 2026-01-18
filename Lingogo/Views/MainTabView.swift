//
//  MainTabView.swift
//  Lingogo
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var userStatsManager: UserStatsManager

    var body: some View {
        TabView(selection: $selectedTab) {
            LearnView()
                .tabItem {
                    Label("Learn", systemImage: "book.fill")
                }
                .tag(0)

            PracticeView()
                .tabItem {
                    Label("Practice", systemImage: "brain.head.profile")
                }
                .tag(1)

            TranslateView()
                .tabItem {
                    Label("Translate", systemImage: "character.bubble")
                }
                .tag(2)

            LeaderboardView()
                .tabItem {
                    Label("Leagues", systemImage: "trophy.fill")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(4)
        }
        .accentColor(.green)
        .task {
            await userStatsManager.fetchStats()
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthManager.shared)
        .environmentObject(LanguageManager.shared)
        .environmentObject(UserStatsManager.shared)
}
