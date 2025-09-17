import SwiftUI

/// Component displaying recent workout activities and achievements
struct RecentActivityFeed: View {
    let activities: [RecentActivityItem]
    let onActivityTap: (RecentActivityItem) -> Void
    
    private let maxVisibleItems = 5
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.title2)
                    .foregroundColor(.purple)
                
                Text("Recent Activity")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if activities.count > maxVisibleItems {
                    Button("View All") {
                        // TODO: Navigate to full activity history
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
            
            // Activity list
            if activities.isEmpty {
                EmptyActivityState()
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(Array(activities.prefix(maxVisibleItems).enumerated()), id: \.element.id) { index, activity in
                        ActivityRow(
                            activity: activity,
                            isLast: index == min(activities.count, maxVisibleItems) - 1,
                            onTap: { onActivityTap(activity) }
                        )
                    }
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Activity Row

private struct ActivityRow: View {
    let activity: RecentActivityItem
    let isLast: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Activity icon
                ZStack {
                    Circle()
                        .fill(activity.type.color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: activity.type.systemImage)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(activity.type.color)
                }
                
                // Activity content
                VStack(alignment: .leading, spacing: 2) {
                    Text(activity.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(activity.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Timestamp
                VStack(alignment: .trailing, spacing: 2) {
                    Text(timeAgo(from: activity.timestamp))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    if activity.type == .achievementEarned {
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundColor(.accentColor)
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .overlay(
            // Separator line
            Rectangle()
                .fill(Color(.separator))
                .frame(height: 0.5)
                .opacity(isLast ? 0 : 1),
            alignment: .bottom
        )
    }
    
    private func timeAgo(from date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDate(date, inSameDayAs: now) {
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            return formatter.string(from: date)
        } else {
            let components = calendar.dateComponents([.day], from: date, to: now)
            if let days = components.day {
                if days == 1 {
                    return "Yesterday"
                } else if days <= 7 {
                    return "\(days)d ago"
                } else {
                    let formatter = DateFormatter()
                    formatter.dateFormat = "MMM d"
                    return formatter.string(from: date)
                }
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "MMM d"
                return formatter.string(from: date)
            }
        }
    }
}

// MARK: - Empty State

private struct EmptyActivityState: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "clock.badge.questionmark")
                .font(.title2)
                .foregroundColor(.gray)
            
            Text("No recent activity")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text("Complete your first workout to see activity here")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 16)
    }
}

// MARK: - Activity Detail Sheet

struct ActivityDetailSheet: View {
    let activity: RecentActivityItem
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Activity header
                    HStack {
                        ZStack {
                            Circle()
                                .fill(activity.type.color.opacity(0.15))
                                .frame(width: 60, height: 60)
                            
                            Image(systemName: activity.type.systemImage)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(activity.type.color)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(activity.title)
                                .font(.title3)
                                .fontWeight(.semibold)
                            
                            Text(formatFullDate(activity.timestamp))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    
                    // Activity details
                    if let routine = activity.routine {
                        RoutineDetails(routine: routine)
                    } else if let achievement = activity.achievement {
                        AchievementDetails(achievement: achievement)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Activity Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func formatFullDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Detail Components

private struct RoutineDetails: View {
    let routine: Routine
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Workout Details")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                ActivityDetailRow(
                    title: "Routine",
                    value: routine.safeName
                )
                
                ActivityDetailRow(
                    title: "Exercises",
                    value: "\(routine.exerciseCount)"
                )
                
                ActivityDetailRow(
                    title: "Estimated Duration",
                    value: "\(routine.estimatedDuration) minutes"
                )
                
                if let focus = routine.primaryFocus, !focus.isEmpty {
                    ActivityDetailRow(
                        title: "Focus",
                        value: focus.capitalized
                    )
                }
                
                ActivityDetailRow(
                    title: "Difficulty",
                    value: routine.difficulty.displayName
                )
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

private struct AchievementDetails: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Achievement Details")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                ActivityDetailRow(
                    title: "Category",
                    value: achievement.category.displayName
                )
                
                ActivityDetailRow(
                    title: "Rarity",
                    value: achievement.rarity.displayName
                )
                
                ActivityDetailRow(
                    title: "Points",
                    value: "\(achievement.points) XP"
                )
                
                if achievement.isEarned, let earnedDate = achievement.earnedDate {
                    ActivityDetailRow(
                        title: "Earned",
                        value: formatDate(earnedDate)
                    )
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Description")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Text(achievement.description)
                    .font(.body)
                    .foregroundColor(.primary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

private struct ActivityDetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        RecentActivityFeed(
            activities: [
                RecentActivityItem(
                    id: UUID(),
                    type: .workoutCompleted,
                    title: "Completed Upper Body Strength",
                    subtitle: "45 minutes • 8 exercises",
                    timestamp: Date().addingTimeInterval(-3600),
                    routine: nil,
                    achievement: nil
                ),
                RecentActivityItem(
                    id: UUID(),
                    type: .achievementEarned,
                    title: "🏆 First Workout",
                    subtitle: "Complete your first workout session",
                    timestamp: Date().addingTimeInterval(-7200),
                    routine: nil,
                    achievement: nil
                ),
                RecentActivityItem(
                    id: UUID(),
                    type: .personalRecord,
                    title: "New Personal Record!",
                    subtitle: "Bench Press: 225 lbs",
                    timestamp: Date().addingTimeInterval(-86400),
                    routine: nil,
                    achievement: nil
                )
            ],
            onActivityTap: { _ in }
        )
        
        RecentActivityFeed(
            activities: [],
            onActivityTap: { _ in }
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
