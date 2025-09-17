import SwiftUI

/// Card component for displaying achievements with progress and badges
struct AchievementCard: View {
    let achievement: Achievement
    @State private var showDetails = false
    @State private var animateProgress = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Achievement Content
            VStack(spacing: 12) {
                // Badge and Title
                HStack(spacing: 12) {
                    achievementBadge
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(achievement.title)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .lineLimit(2)
                        
                        Text(achievement.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(3)
                    }
                    
                    Spacer()
                    
                    // Rarity Indicator
                    rarityIndicator
                }
                
                // Progress Bar (if not earned)
                if !achievement.isEarned {
                    progressBar
                }
                
                // Achievement Details
                achievementDetails
            }
            .padding()
        }
        .background(cardBackground)
        .cornerRadius(12)
        .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: 2)
        .scaleEffect(achievement.isEarned ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: achievement.isEarned)
        .onTapGesture {
            showDetails.toggle()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) {
                animateProgress = true
            }
        }
        .sheet(isPresented: $showDetails) {
            AchievementDetailView(achievement: achievement)
        }
    }
    
    // MARK: - Achievement Badge
    
    private var achievementBadge: some View {
        ZStack {
            // Background Circle
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: achievement.badge.backgroundColor),
                            Color(hex: achievement.badge.borderColor)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay(
                    Circle()
                        .stroke(Color(hex: achievement.badge.borderColor), lineWidth: 2)
                )
            
            // Icon
            Image(systemName: achievement.badge.iconName)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.3), radius: 1, x: 0, y: 1)
            
            // Glow Effect (for earned achievements)
            if achievement.isEarned && achievement.badge.glowEffect {
                Circle()
                    .fill(Color(hex: achievement.badge.backgroundColor).opacity(0.3))
                    .frame(width: 60, height: 60)
                    .blur(radius: 8)
                    .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: achievement.isEarned)
            }
            
            // Lock Overlay (for locked achievements)
            if !achievement.isUnlocked && achievement.progress < 0.1 {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "lock.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    )
            }
        }
    }
    
    // MARK: - Rarity Indicator
    
    private var rarityIndicator: some View {
        VStack(spacing: 4) {
            // Points
            Text("\(achievement.points)")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(Color(hex: achievement.rarity.color))
            
            // Rarity Badge
            Text(achievement.rarity.displayName)
                .font(.caption2)
                .fontWeight(.medium)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color(hex: achievement.rarity.color).opacity(0.1))
                .foregroundColor(Color(hex: achievement.rarity.color))
                .cornerRadius(4)
        }
    }
    
    // MARK: - Progress Bar
    
    private var progressBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Progress")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(achievement.progressPercentage)%")
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 6)
                        .cornerRadius(3)
                    
                    // Progress Fill
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: achievement.badge.backgroundColor),
                                    Color(hex: achievement.badge.borderColor)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: animateProgress ? geometry.size.width * achievement.progress : 0,
                            height: 6
                        )
                        .cornerRadius(3)
                        .animation(.easeInOut(duration: 1.5), value: animateProgress)
                }
            }
            .frame(height: 6)
        }
    }
    
    // MARK: - Achievement Details
    
    private var achievementDetails: some View {
        HStack {
            // Category
            HStack(spacing: 4) {
                Image(systemName: achievement.category.systemImageName)
                    .font(.caption2)
                    .foregroundColor(Color(hex: achievement.category.color))
                
                Text(achievement.category.displayName)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Earned Date or Progress Status
            if achievement.isEarned {
                if let earnedDate = achievement.earnedDate {
                    Text("Earned \(earnedDate.formatted(.dateTime.month().day()))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            } else if achievement.progress > 0 {
                Text("In Progress")
                    .font(.caption2)
                    .foregroundColor(.orange)
            } else {
                Text("Locked")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var cardBackground: some View {
        if achievement.isEarned {
            return AnyView(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: achievement.rarity.color).opacity(0.1),
                        Color.clear
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .background(.regularMaterial)
            )
        } else {
            return AnyView(Color(.systemBackground))
        }
    }
    
    private var shadowColor: Color {
        if achievement.isEarned {
            return Color(hex: achievement.rarity.color).opacity(0.3)
        } else {
            return .gray.opacity(0.1)
        }
    }
    
    private var shadowRadius: CGFloat {
        achievement.isEarned ? 6 : 2
    }
}

// MARK: - Achievement Detail View

struct AchievementDetailView: View {
    let achievement: Achievement
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Large Badge
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: achievement.badge.backgroundColor),
                                        Color(hex: achievement.badge.borderColor)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .overlay(
                                Circle()
                                    .stroke(Color(hex: achievement.badge.borderColor), lineWidth: 4)
                            )
                        
                        Image(systemName: achievement.badge.iconName)
                            .font(.system(size: 60, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 2)
                    }
                    .padding(.top, 20)
                    
                    // Title and Description
                    VStack(spacing: 8) {
                        Text(achievement.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text(achievement.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Achievement Stats
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        statCard("Category", value: achievement.category.displayName, icon: achievement.category.systemImageName)
                        statCard("Rarity", value: achievement.rarity.displayName, icon: "star.fill")
                        statCard("Points", value: "\(achievement.points)", icon: "trophy.fill")
                        statCard("Progress", value: "\(achievement.progressPercentage)%", icon: "chart.line.uptrend.xyaxis")
                    }
                    
                    // Requirements
                    requirementSection
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Achievement")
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
    
    private func statCard(_ title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
    
    private var requirementSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Requirements")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 8) {
                requirementItem("Target", value: formatTargetValue())
                
                if let timeframe = achievement.requirement.timeframe {
                    requirementItem("Timeframe", value: timeframe.displayName)
                }
                
                if achievement.requirement.consecutiveRequired {
                    requirementItem("Type", value: "Must be consecutive")
                }
            }
            .padding()
            .background(.regularMaterial)
            .cornerRadius(12)
        }
    }
    
    private func requirementItem(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
        }
    }
    
    private func formatTargetValue() -> String {
        let target = achievement.requirement.targetValue
        
        switch achievement.type {
        case .count:
            return "\(Int(target)) workouts"
        case .streak:
            return "\(Int(target)) days"
        case .milestone:
            return "Complete once"
        case .cumulative:
            return "\(Int(target)) total"
        case .frequency:
            return "\(Int(target)) per timeframe"
        case .performance:
            if let metadata = achievement.requirement.metadata,
               let type = metadata["type"] {
                switch type {
                case "workout_duration_minutes":
                    return "\(Int(target)) minutes"
                case "total_weight_single_workout":
                    return "\(Int(target)) lbs"
                case "weight_increase_percentage":
                    return "\(Int(target))% increase"
                default:
                    return "\(Int(target))"
                }
            }
            return "\(Int(target))"
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        LazyVStack(spacing: 16) {
            AchievementCard(
                achievement: Achievement(
                    title: "First Steps",
                    description: "Complete your first workout",
                    category: .milestones,
                    type: .milestone,
                    requirement: AchievementRequirement(targetValue: 1),
                    badge: AchievementBadge(iconName: "figure.walk", backgroundColor: "#34C759", borderColor: "#30D158"),
                    points: 50,
                    rarity: .common,
                    isEarned: true,
                    earnedDate: Date(),
                    progress: 1.0
                )
            )
            
            AchievementCard(
                achievement: Achievement(
                    title: "Week Warrior",
                    description: "Complete 7 consecutive days of workouts",
                    category: .consistency,
                    type: .streak,
                    requirement: AchievementRequirement(targetValue: 7, consecutiveRequired: true),
                    badge: AchievementBadge(iconName: "calendar.badge.checkmark", backgroundColor: "#007AFF", borderColor: "#34AADC"),
                    points: 200,
                    rarity: .uncommon,
                    isEarned: false,
                    progress: 0.6
                )
            )
            
            AchievementCard(
                achievement: Achievement(
                    title: "Iron Will",
                    description: "Complete 30 consecutive days of workouts",
                    category: .consistency,
                    type: .streak,
                    requirement: AchievementRequirement(targetValue: 30, consecutiveRequired: true),
                    badge: AchievementBadge(iconName: "flame.fill", backgroundColor: "#FF3B30", borderColor: "#FF2D92", glowEffect: true),
                    points: 1000,
                    rarity: .epic,
                    isEarned: false,
                    progress: 0.0
                )
            )
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
