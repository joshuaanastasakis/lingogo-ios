//
//  CourseCard.swift
//  Lingogo
//

import SwiftUI

struct CourseCard: View {
    let course: Course

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(course.level)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(levelColor)
                        .cornerRadius(4)

                    Text(course.title)
                        .font(.title2.bold())
                }

                Spacer()

                Image(systemName: course.iconName ?? "book.fill")
                    .font(.title)
                    .foregroundColor(levelColor)
            }

            Text(course.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)

            // Units
            if let units = course.units {
                VStack(spacing: 12) {
                    ForEach(units) { unit in
                        UnitRow(unit: unit)
                    }
                }
            }

            // XP info
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                Text("\(course.totalXp) XP")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }

    private var levelColor: Color {
        switch course.level {
        case "A1": return .green
        case "A2": return .blue
        case "B1": return .purple
        case "B2": return .orange
        case "C1": return .red
        case "C2": return .pink
        default: return .gray
        }
    }
}

struct UnitRow: View {
    let unit: Unit
    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 8) {
            Button {
                withAnimation {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    // Crown indicator
                    Image(systemName: unit.isCheckpoint ? "flag.checkered.circle.fill" : "circle.fill")
                        .foregroundColor(unit.isCheckpoint ? .yellow : progressColor)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(unit.title)
                            .font(.headline)
                            .foregroundColor(.primary)

                        if let progress = unit.progress {
                            Text("\(progress.lessonsCompleted)/\(progress.totalLessons) lessons")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)

            if isExpanded, let lessons = unit.lessons {
                VStack(spacing: 8) {
                    ForEach(lessons) { lesson in
                        NavigationLink(destination: LessonView(lessonId: lesson.id)) {
                            LessonRow(lesson: lesson)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.leading, 32)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var progressColor: Color {
        guard let progress = unit.progress else { return .gray }
        if progress.isCompleted { return .green }
        if progress.lessonsCompleted > 0 { return .blue }
        return .gray
    }
}

struct LessonRow: View {
    let lesson: Lesson

    var body: some View {
        HStack {
            // Status indicator
            ZStack {
                Circle()
                    .stroke(statusColor, lineWidth: 2)
                    .frame(width: 24, height: 24)

                if lesson.progress?.isCompleted == true {
                    Image(systemName: lesson.progress?.isPerfect == true ? "star.fill" : "checkmark")
                        .font(.caption)
                        .foregroundColor(statusColor)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.title)
                    .font(.subheadline)
                    .foregroundColor(.primary)

                HStack(spacing: 8) {
                    Label("\(lesson.xpReward) XP", systemImage: "star.fill")
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    if let minutes = lesson.estimatedMinutes {
                        Label("\(minutes) min", systemImage: "clock")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }

    private var statusColor: Color {
        guard let progress = lesson.progress else { return .gray }
        if progress.isPerfect { return .yellow }
        if progress.isCompleted { return .green }
        return .gray
    }
}

#Preview {
    CourseCard(course: Course(
        id: "1",
        languageCode: "el",
        level: "A1",
        title: "Greek Foundations",
        description: "Master the Greek alphabet and basic vocabulary",
        orderIndex: 1,
        isActive: true,
        iconName: "book.fill",
        totalXp: 500,
        units: nil
    ))
    .padding()
}
