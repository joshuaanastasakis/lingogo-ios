//
//  AchievementsView.swift
//  Lingogo
//

import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject var userStatsManager: UserStatsManager
    @State private var selectedCategory = 0

    let categories = ["All", "Learning", "Streak", "Practice", "Social"]

    var filteredAchievements: [Achievement] {
        let achievements = userStatsManager.achievements
        if selectedCategory == 0 {
            return achievements
        }
        let category = categories[selectedCategory].lowercased()
        return achievements.filter { $0.category == category }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Progress summary
            progressSummary

            // Category filter
            categoryFilter

            // Achievements grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(filteredAchievements) { achievement in
                        AchievementCard(achievement: achievement)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Achievements")
        .task {
            await userStatsManager.fetchAchievements()
        }
    }

    private var progressSummary: some View {
        let unlocked = userStatsManager.achievements.filter { $0.isUnlocked == true }.count
        let total = userStatsManager.achievements.count

        return VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                    .frame(width: 100, height: 100)

                Circle()
                    .trim(from: 0, to: CGFloat(unlocked) / CGFloat(max(total, 1)))
                    .stroke(Color.yellow, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-90))

                VStack {
                    Text("\(unlocked)")
                        .font(.title.bold())
                    Text("of \(total)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Text("Achievements Unlocked")
                .font(.headline)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color.yellow.opacity(0.2), Color.orange.opacity(0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories.indices, id: \.self) { index in
                    Button {
                        withAnimation {
                            selectedCategory = index
                        }
                    } label: {
                        Text(categories[index])
                            .font(.subheadline.bold())
                            .foregroundColor(selectedCategory == index ? .white : .primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(selectedCategory == index ? Color.yellow : Color(.systemGray5))
                            .cornerRadius(20)
                    }
                }
            }
            .padding()
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked == true ? Color.yellow.opacity(0.2) : Color.gray.opacity(0.2))
                    .frame(width: 70, height: 70)

                Image(systemName: achievement.iconName)
                    .font(.title)
                    .foregroundColor(achievement.isUnlocked == true ? .yellow : .gray)
            }

            // Name
            Text(achievement.name)
                .font(.headline)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            // Description
            Text(achievement.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            // Progress or unlock date
            if achievement.isUnlocked == true {
                if let unlockedAt = achievement.unlockedAt {
                    Text("Unlocked \(unlockedAt, style: .date)")
                        .font(.caption2)
                        .foregroundColor(.green)
                }
            } else {
                // Progress bar
                VStack(spacing: 4) {
                    ProgressView(value: achievement.progress ?? 0)
                        .tint(.yellow)

                    Text("\(Int((achievement.progress ?? 0) * 100))%")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            // XP reward
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.caption2)
                    .foregroundColor(.yellow)
                Text("+\(achievement.xpReward) XP")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        .opacity(achievement.isUnlocked == true ? 1 : 0.7)
    }
}

#Preview {
    NavigationStack {
        AchievementsView()
            .environmentObject(UserStatsManager.shared)
    }
}
