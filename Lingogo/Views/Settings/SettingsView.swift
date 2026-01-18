//
//  SettingsView.swift
//  Lingogo
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var languageManager: LanguageManager

    @AppStorage("dailyGoal") private var dailyGoal = 10
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("soundEffectsEnabled") private var soundEffectsEnabled = true
    @AppStorage("hapticFeedbackEnabled") private var hapticFeedbackEnabled = true

    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                // Account section
                accountSection

                // Learning section
                learningSection

                // Notifications section
                notificationsSection

                // Sound & Haptics section
                soundSection

                // About section
                aboutSection

                // Danger zone
                dangerSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Delete Account", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    Task {
                        await deleteAccount()
                    }
                }
            } message: {
                Text("Are you sure you want to delete your account? This action cannot be undone.")
            }
        }
    }

    private var accountSection: some View {
        Section("Account") {
            if let user = authManager.currentUser {
                HStack {
                    // Avatar
                    if let avatarUrl = user.avatarUrl, let url = URL(string: avatarUrl) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                        }
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 50, height: 50)
                            .foregroundColor(.gray)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(user.displayName ?? "User")
                            .font(.headline)
                        Text(user.email ?? "")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)

                NavigationLink(destination: EditProfileView()) {
                    Label("Edit Profile", systemImage: "pencil")
                }
            }
        }
    }

    private var learningSection: some View {
        Section("Learning") {
            // Language
            NavigationLink {
                LanguageSelectionView()
            } label: {
                HStack {
                    Label("Learning Language", systemImage: "globe")
                    Spacer()
                    Text(languageManager.selectedLanguage?.name ?? "Not set")
                        .foregroundColor(.secondary)
                }
            }

            // Daily goal
            NavigationLink {
                DailyGoalView(dailyGoal: $dailyGoal)
            } label: {
                HStack {
                    Label("Daily Goal", systemImage: "target")
                    Spacer()
                    Text("\(dailyGoal) XP")
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private var notificationsSection: some View {
        Section("Notifications") {
            Toggle(isOn: $notificationsEnabled) {
                Label("Practice Reminders", systemImage: "bell.fill")
            }

            if notificationsEnabled {
                NavigationLink(destination: ReminderSettingsView()) {
                    Label("Reminder Time", systemImage: "clock")
                }
            }
        }
    }

    private var soundSection: some View {
        Section("Sound & Haptics") {
            Toggle(isOn: $soundEffectsEnabled) {
                Label("Sound Effects", systemImage: "speaker.wave.2.fill")
            }

            Toggle(isOn: $hapticFeedbackEnabled) {
                Label("Haptic Feedback", systemImage: "hand.tap.fill")
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            Link(destination: URL(string: "https://lingogo.app/privacy")!) {
                Label("Privacy Policy", systemImage: "hand.raised.fill")
            }

            Link(destination: URL(string: "https://lingogo.app/terms")!) {
                Label("Terms of Service", systemImage: "doc.text.fill")
            }

            HStack {
                Label("Version", systemImage: "info.circle")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }
        }
    }

    private var dangerSection: some View {
        Section {
            Button(role: .destructive) {
                showDeleteConfirmation = true
            } label: {
                Label("Delete Account", systemImage: "trash.fill")
            }
        }
    }

    private func deleteAccount() async {
        do {
            try await authManager.deleteAccount()
            dismiss()
        } catch {
            print("Error deleting account: \(error)")
        }
    }
}

struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthManager

    @State private var displayName = ""
    @State private var isSaving = false

    var body: some View {
        Form {
            Section("Display Name") {
                TextField("Name", text: $displayName)
            }
        }
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    Task {
                        await saveProfile()
                    }
                }
                .disabled(isSaving)
            }
        }
        .onAppear {
            displayName = authManager.currentUser?.displayName ?? ""
        }
    }

    private func saveProfile() async {
        isSaving = true
        // Save profile logic
        isSaving = false
        dismiss()
    }
}

struct LanguageSelectionView: View {
    @EnvironmentObject var languageManager: LanguageManager

    var body: some View {
        List {
            ForEach(languageManager.availableLanguages) { language in
                Button {
                    languageManager.selectLanguage(language)
                } label: {
                    HStack {
                        Text(language.flagEmoji)
                            .font(.title)
                        Text(language.name)
                            .foregroundColor(.primary)
                        Spacer()
                        if languageManager.selectedLanguage?.code == language.code {
                            Image(systemName: "checkmark")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
        }
        .navigationTitle("Language")
    }
}

struct DailyGoalView: View {
    @Binding var dailyGoal: Int

    let goals = [10, 20, 30, 50]

    var body: some View {
        List {
            ForEach(goals, id: \.self) { goal in
                Button {
                    dailyGoal = goal
                } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("\(goal) XP")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text(goalDescription(goal))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        if dailyGoal == goal {
                            Image(systemName: "checkmark")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
        }
        .navigationTitle("Daily Goal")
    }

    private func goalDescription(_ goal: Int) -> String {
        switch goal {
        case 10: return "Casual - 5 min/day"
        case 20: return "Regular - 10 min/day"
        case 30: return "Serious - 15 min/day"
        case 50: return "Intense - 20 min/day"
        default: return ""
        }
    }
}

struct ReminderSettingsView: View {
    @State private var reminderTime = Date()

    var body: some View {
        Form {
            DatePicker("Reminder Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
        }
        .navigationTitle("Reminder Time")
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthManager.shared)
        .environmentObject(LanguageManager.shared)
}
