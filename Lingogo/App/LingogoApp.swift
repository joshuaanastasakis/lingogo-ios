//
//  LingogoApp.swift
//  Lingogo
//
//  A language learning app for iOS and macOS
//

import SwiftUI

@main
struct LingogoApp: App {
    @StateObject private var authManager = AuthManager.shared
    @StateObject private var languageManager = LanguageManager.shared
    @StateObject private var userStatsManager = UserStatsManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .environmentObject(languageManager)
                .environmentObject(userStatsManager)
        }
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1200, height: 800)

        Settings {
            SettingsView()
                .environmentObject(authManager)
                .environmentObject(languageManager)
        }
        #endif
    }
}
