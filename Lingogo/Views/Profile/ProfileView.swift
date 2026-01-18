//
//  ProfileView.swift
//  Lingogo
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var userStatsManager: UserStatsManager
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile header
                    profileHeader

                    // Stats grid
                    statsGrid

                    // Achievements section
                    achievementsSection

                    // Action buttons
                    actionButtons
                }
                .padding()
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .task {
                await userStatsManager.fetchStats()
                await userStatsManager.fetchAchievements()
            }
        }
    }

    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar
            if let avatarUrl = authManager.currentUser?.avatarUrl,
               let url = URL(string: avatarUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                }
                .frame(width: 100, height: 100)
                .clipShape(Circle())
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.gray)
            }

            // Name and email
            VStack(spacing: 4) {
                Text(authManager.currentUser?.displayName ?? "User")
                    .font(.title2.bold())

                Text(authManager.currentUser?.email ?? "")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            // League badge
            if let stats = userStatsManager.stats {
                HStack(spacing: 8) {
                    Text(stats.leagueEmoji)
                        .font(.title)
                    Text("\(stats.league) League")
                        .font(.headline)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
                .cornerRadius(20)
            }
        }
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            if let stats = userStatsManager.stats {
                StatCard(
                    icon: "star.fill",
                    iconColor: .yellow,
                    value: "\(stats.totalXp)",
                    label: "Total XP"
                )

                StatCard(
                    icon: "flame.fill",
                    iconColor: .orange,
                    value: "\(stats.currentStreak)",
                    label: "Day Streak"
                )

                StatCard(
                    icon: "trophy.fill",
                    iconColor: .purple,
                    value: "\(stats.perfectLessons)",
                    label: "Perfect"
                )

                StatCard(
                    icon: "flame.fill",
                    iconColor: .red,
                    value: "\(stats.longestStreak)",
                    label: "Best Streak"
                )

                StatCard(
                    icon: "heart.fill",
                    iconColor: .red,
                    value: stats.heartsDisplay,
                    label: "Hearts"
                )

                StatCard(
                    icon: "diamond.fill",
                    iconColor: .cyan,
                    value: "\(stats.gems)",
                    label: "Gems"
                )
            }
        }
    }

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Achievements")
                    .font(.headline)

                Spacer()

                NavigationLink(destination: AchievementsView()) {
                    Text("See All")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(userStatsManager.achievements.filter { $0.isUnlocked == true }.prefix(5)) { achievement in
                        AchievementBadge(achievement: achievement)
                    }
                }
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            NavigationLink(destination: ShopView()) {
                HStack {
                    Image(systemName: "cart.fill")
                    Text("Shop")
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .buttonStyle(.plain)

            NavigationLink(destination: StatsView()) {
                HStack {
                    Image(systemName: "chart.bar.fill")
                    Text("Statistics")
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .buttonStyle(.plain)

            Button {
                authManager.signOut()
            } label: {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text("Sign Out")
                    Spacer()
                }
                .padding()
                .foregroundColor(.red)
                .background(Color.red.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let iconColor: Color
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(iconColor)

            Text(value)
                .font(.title3.bold())

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct AchievementBadge: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: achievement.iconName)
                .font(.title)
                .foregroundColor(.yellow)

            Text(achievement.name)
                .font(.caption)
                .lineLimit(1)
        }
        .frame(width: 80)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthManager.shared)
        .environmentObject(UserStatsManager.shared)
}
