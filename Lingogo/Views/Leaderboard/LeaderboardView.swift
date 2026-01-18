//
//  LeaderboardView.swift
//  Lingogo
//

import SwiftUI

struct LeaderboardView: View {
    @EnvironmentObject var userStatsManager: UserStatsManager
    @State private var leaderboard: [LeaderboardEntry] = []
    @State private var isLoading = true
    @State private var selectedTimeframe = 0 // 0 = weekly, 1 = all-time

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // League header
                leagueHeader

                // Timeframe selector
                timeframeSelector

                // Leaderboard list
                if isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else {
                    leaderboardList
                }
            }
            .navigationTitle("Leaderboard")
            .task {
                await loadLeaderboard()
            }
        }
    }

    private var leagueHeader: some View {
        VStack(spacing: 12) {
            if let stats = userStatsManager.stats {
                // League icon
                Text(stats.leagueEmoji)
                    .font(.system(size: 60))

                Text("\(stats.league) League")
                    .font(.title2.bold())

                Text("Week \(weekNumber)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                // Promotion/demotion info
                HStack(spacing: 20) {
                    VStack {
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundColor(.green)
                        Text("Top 10")
                            .font(.caption)
                        Text("Promote")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    VStack {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.gray)
                        Text("11-25")
                            .font(.caption)
                        Text("Stay")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    VStack {
                        Image(systemName: "arrow.down.circle.fill")
                            .foregroundColor(.red)
                        Text("26-30")
                            .font(.caption)
                        Text("Demote")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    private var timeframeSelector: some View {
        Picker("Timeframe", selection: $selectedTimeframe) {
            Text("This Week").tag(0)
            Text("All Time").tag(1)
        }
        .pickerStyle(.segmented)
        .padding()
        .onChange(of: selectedTimeframe) { _, _ in
            Task {
                await loadLeaderboard()
            }
        }
    }

    private var leaderboardList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(Array(leaderboard.enumerated()), id: \.element.id) { index, entry in
                    LeaderboardRow(
                        rank: index + 1,
                        entry: entry,
                        isCurrentUser: entry.userId == userStatsManager.stats?.userId
                    )
                }
            }
            .padding()
        }
    }

    private var weekNumber: Int {
        Calendar.current.component(.weekOfYear, from: Date())
    }

    private func loadLeaderboard() async {
        isLoading = true

        do {
            leaderboard = try await userStatsManager.fetchLeaderboard(
                timeframe: selectedTimeframe == 0 ? "weekly" : "allTime"
            )
        } catch {
            print("Error loading leaderboard: \(error)")
        }

        isLoading = false
    }
}

struct LeaderboardRow: View {
    let rank: Int
    let entry: LeaderboardEntry
    let isCurrentUser: Bool

    var body: some View {
        HStack(spacing: 16) {
            // Rank
            rankBadge

            // Avatar
            if let avatarUrl = entry.avatarUrl, let url = URL(string: avatarUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                }
                .frame(width: 44, height: 44)
                .clipShape(Circle())
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 44, height: 44)
                    .foregroundColor(.gray)
            }

            // Name
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.displayName)
                    .font(.headline)
                    .foregroundColor(isCurrentUser ? .green : .primary)

                if isCurrentUser {
                    Text("You")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }

            Spacer()

            // XP
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                Text("\(entry.xp)")
                    .font(.headline)
            }
        }
        .padding()
        .background(isCurrentUser ? Color.green.opacity(0.1) : Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isCurrentUser ? Color.green : Color.clear, lineWidth: 2)
        )
    }

    private var rankBadge: some View {
        Group {
            if rank <= 3 {
                ZStack {
                    Circle()
                        .fill(medalColor)
                        .frame(width: 32, height: 32)

                    Text("\(rank)")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                }
            } else {
                Text("\(rank)")
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .frame(width: 32)
            }
        }
    }

    private var medalColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .orange
        default: return .clear
        }
    }
}

#Preview {
    LeaderboardView()
        .environmentObject(UserStatsManager.shared)
}
