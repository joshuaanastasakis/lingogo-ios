//
//  StatsView.swift
//  Lingogo
//

import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var userStatsManager: UserStatsManager
    @State private var dailyActivity: [DailyActivity] = []
    @State private var isLoading = true
    @State private var selectedTimeframe = 0 // 0 = week, 1 = month, 2 = year

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Summary cards
                summaryCards

                // XP Chart
                xpChart

                // Activity heatmap
                activitySection

                // Detailed stats
                detailedStats
            }
            .padding()
        }
        .navigationTitle("Statistics")
        .task {
            await loadStats()
        }
    }

    private var summaryCards: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            if let stats = userStatsManager.stats {
                SummaryCard(
                    title: "Total XP",
                    value: "\(stats.totalXp)",
                    icon: "star.fill",
                    color: .yellow
                )

                SummaryCard(
                    title: "Current Streak",
                    value: "\(stats.currentStreak) days",
                    icon: "flame.fill",
                    color: .orange
                )

                SummaryCard(
                    title: "Lessons",
                    value: "\(stats.lessonsCompleted)",
                    icon: "book.fill",
                    color: .green
                )

                SummaryCard(
                    title: "Perfect",
                    value: "\(stats.perfectLessons)",
                    icon: "trophy.fill",
                    color: .purple
                )
            }
        }
    }

    private var xpChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("XP Progress")
                    .font(.headline)

                Spacer()

                Picker("Timeframe", selection: $selectedTimeframe) {
                    Text("Week").tag(0)
                    Text("Month").tag(1)
                    Text("Year").tag(2)
                }
                .pickerStyle(.segmented)
                .frame(width: 180)
            }

            if #available(iOS 16.0, *) {
                Chart(dailyActivity) { activity in
                    BarMark(
                        x: .value("Date", activity.date, unit: .day),
                        y: .value("XP", activity.xpEarned)
                    )
                    .foregroundStyle(Color.green.gradient)
                }
                .frame(height: 200)
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { value in
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                    }
                }
            } else {
                // Fallback for older iOS
                SimpleBarChart(data: dailyActivity)
                    .frame(height: 200)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private var activitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.headline)

            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { dayOffset in
                    let date = Calendar.current.date(byAdding: .day, value: -6 + dayOffset, to: Date())!
                    let activity = dailyActivity.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
                    let hasActivity = (activity?.xpEarned ?? 0) > 0

                    VStack(spacing: 4) {
                        Text(dayLabel(for: date))
                            .font(.caption2)
                            .foregroundColor(.secondary)

                        Circle()
                            .fill(hasActivity ? Color.green : Color.gray.opacity(0.3))
                            .frame(width: 32, height: 32)
                            .overlay(
                                hasActivity ? Image(systemName: "checkmark")
                                    .font(.caption)
                                    .foregroundColor(.white) : nil
                            )
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private var detailedStats: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("All Time Stats")
                .font(.headline)

            if let stats = userStatsManager.stats {
                VStack(spacing: 12) {
                    StatRow(label: "Words Learned", value: "\(stats.wordsLearned)")
                    Divider()
                    StatRow(label: "Longest Streak", value: "\(stats.longestStreak) days")
                    Divider()
                    StatRow(label: "Time Spent", value: formatTime(stats.totalTimeSpent))
                    Divider()
                    StatRow(label: "Accuracy", value: "\(Int(stats.averageAccuracy * 100))%")
                    Divider()
                    StatRow(label: "League", value: stats.league)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private func dayLabel(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return String(formatter.string(from: date).prefix(1))
    }

    private func formatTime(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    private func loadStats() async {
        isLoading = true

        do {
            dailyActivity = try await userStatsManager.fetchDailyActivity(days: 30)
        } catch {
            print("Error loading stats: \(error)")
            // Generate sample data
            dailyActivity = (0..<7).map { offset in
                DailyActivity(
                    id: "\(offset)",
                    date: Calendar.current.date(byAdding: .day, value: -offset, to: Date())!,
                    xpEarned: Int.random(in: 0...50),
                    lessonsCompleted: Int.random(in: 0...3),
                    practiceMinutes: Int.random(in: 0...20),
                    streakMaintained: true
                )
            }
        }

        isLoading = false
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(value)
                        .font(.title2.bold())
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}

struct SimpleBarChart: View {
    let data: [DailyActivity]

    var maxXp: Int {
        data.map(\.xpEarned).max() ?? 1
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(data.suffix(7)) { activity in
                VStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.green)
                        .frame(height: CGFloat(activity.xpEarned) / CGFloat(max(maxXp, 1)) * 150)
                }
            }
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        StatsView()
            .environmentObject(UserStatsManager.shared)
    }
}
