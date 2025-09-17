import SwiftUI

/// Component for displaying AI-generated progress recommendations
struct ProgressRecommendationsView: View {
    let recommendations: [ProgressRecommendation]
    let personality: AICoachPersonality
    @State private var expandedRecommendations: Set<String> = []
    @State private var dismissedRecommendations: Set<String> = []
    
    var visibleRecommendations: [ProgressRecommendation] {
        recommendations.filter { !dismissedRecommendations.contains($0.title) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            RecommendationsHeaderView(
                personality: personality,
                count: visibleRecommendations.count
            )
            
            if visibleRecommendations.isEmpty {
                EmptyRecommendationsView()
            } else {
                // Recommendations List
                LazyVStack(spacing: 12) {
                    ForEach(visibleRecommendations, id: \.title) { recommendation in
                        RecommendationCard(
                            recommendation: recommendation,
                            personality: personality,
                            isExpanded: expandedRecommendations.contains(recommendation.title),
                            onToggleExpanded: {
                                toggleRecommendation(recommendation.title)
                            },
                            onDismiss: {
                                dismissRecommendation(recommendation.title)
                            }
                        )
                    }
                }
            }
        }
    }
    
    private func toggleRecommendation(_ title: String) {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            if expandedRecommendations.contains(title) {
                expandedRecommendations.remove(title)
            } else {
                expandedRecommendations.insert(title)
            }
        }
    }
    
    private func dismissRecommendation(_ title: String) {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            dismissedRecommendations.insert(title)
            expandedRecommendations.remove(title)
        }
    }
}

// MARK: - Recommendations Header View

private struct RecommendationsHeaderView: View {
    let personality: AICoachPersonality
    let count: Int
    
    var body: some View {
        HStack(spacing: 12) {
            CoachAvatarView(personality: personality, size: 40)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Progress Recommendations")
                    .font(.headline)
                    .fontWeight(.bold)
                
                Text("\(count) personalized suggestions")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "lightbulb.max.fill")
                .foregroundColor(.yellow)
                .font(.title3)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Recommendation Card

private struct RecommendationCard: View {
    let recommendation: ProgressRecommendation
    let personality: AICoachPersonality
    let isExpanded: Bool
    let onToggleExpanded: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Card Content
            Button(action: onToggleExpanded) {
                VStack(alignment: .leading, spacing: 12) {
                    // Header Row
                    HStack {
                        RecommendationTypeIcon(type: recommendation.type)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(recommendation.title)
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.leading)
                            
                            PriorityBadge(priority: recommendation.priority)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 8) {
                            Button(action: onDismiss) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                                    .font(.title3)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .rotationEffect(.degrees(isExpanded ? 180 : 0))
                                .animation(.spring(response: 0.3), value: isExpanded)
                        }
                    }
                    
                    // Description Preview
                    Text(recommendation.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(isExpanded ? nil : 2)
                        .animation(.easeInOut, value: isExpanded)
                }
                .padding(16)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Expanded Content
            if isExpanded {
                VStack(alignment: .leading, spacing: 16) {
                    Divider()
                        .padding(.horizontal, 16)
                    
                    // Coach Message
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "quote.bubble.fill")
                                .foregroundColor(personalityColor)
                            
                            Text("Coach's Advice")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }
                        
                        Text(recommendation.personalityMessage)
                            .font(.subheadline)
                            .italic()
                            .lineSpacing(4)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(personalityColor.opacity(0.1))
                            )
                    }
                    .padding(.horizontal, 16)
                    
                    // Action Buttons
                    HStack(spacing: 12) {
                        ActionButton(
                            title: "Apply Suggestion",
                            icon: "checkmark.circle.fill",
                            color: .green,
                            action: {
                                // Handle apply suggestion
                                onDismiss()
                            }
                        )
                        
                        ActionButton(
                            title: "Remind Later",
                            icon: "clock.fill",
                            color: .orange,
                            action: {
                                // Handle remind later
                                onDismiss()
                            }
                        )
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 16)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.95, anchor: .top)),
                    removal: .opacity.combined(with: .scale(scale: 0.95, anchor: .top))
                ))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    isExpanded ? personalityColor.opacity(0.3) : Color.clear,
                    lineWidth: 1
                )
        )
        .padding(.horizontal, 20)
    }
    
    private var personalityColor: Color {
        switch personality {
        case .supportive:
            return .green
        case .drillSergeant:
            return .red
        case .dataAnalyst:
            return .blue
        case .zenMaster:
            return .purple
        }
    }
}

// MARK: - Recommendation Type Icon

private struct RecommendationTypeIcon: View {
    let type: RecommendationType
    
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(gradient: Gradient(colors: [typeColor, typeColor.opacity(0.8)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 40, height: 40)
            
            Image(systemName: typeIcon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
        }
    }
    
    private var typeIcon: String {
        switch type {
        case .frequency:
            return "calendar"
        case .intensity:
            return "flame.fill"
        case .variety:
            return "shuffle"
        case .recovery:
            return "moon.fill"
        }
    }
    
    private var typeColor: Color {
        switch type {
        case .frequency:
            return .blue
        case .intensity:
            return .red
        case .variety:
            return .orange
        case .recovery:
            return .purple
        }
    }
}

// MARK: - Priority Badge

private struct PriorityBadge: View {
    let priority: Int
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<priority, id: \.self) { _ in
                Image(systemName: "star.fill")
                    .font(.caption2)
                    .foregroundColor(.yellow)
            }
            
            Text(priorityText)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
        }
    }
    
    private var priorityText: String {
        switch priority {
        case 3:
            return "High Priority"
        case 2:
            return "Medium Priority"
        case 1:
            return "Low Priority"
        default:
            return "Priority"
        }
    }
}

// MARK: - Action Button

private struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Empty Recommendations View

private struct EmptyRecommendationsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 50))
                .foregroundColor(.green)
            
            Text("You're doing great!")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text("Keep up your current routine. New recommendations will appear as your progress continues.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal, 20)
    }
}

// MARK: - Compact Recommendations View

struct CompactRecommendationsView: View {
    let recommendations: [ProgressRecommendation]
    let personality: AICoachPersonality
    let maxDisplayed: Int = 3
    
    var topRecommendations: [ProgressRecommendation] {
        Array(recommendations.prefix(maxDisplayed))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                
                Text("Quick Recommendations")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if recommendations.count > maxDisplayed {
                    Text("+\(recommendations.count - maxDisplayed) more")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            VStack(spacing: 8) {
                ForEach(topRecommendations, id: \.title) { recommendation in
                    CompactRecommendationRow(
                        recommendation: recommendation,
                        personality: personality
                    )
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Compact Recommendation Row

private struct CompactRecommendationRow: View {
    let recommendation: ProgressRecommendation
    let personality: AICoachPersonality
    
    var body: some View {
        HStack(spacing: 12) {
            RecommendationTypeIcon(type: recommendation.type)
                .scaleEffect(0.7)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(recommendation.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(recommendation.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            PriorityBadge(priority: recommendation.priority)
                .scaleEffect(0.8)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            ProgressRecommendationsView(
                recommendations: [
                    ProgressRecommendation(
                        type: .frequency,
                        title: "Increase Workout Frequency",
                        description: "Try to workout at least 2-3 times per week for better results and consistency.",
                        priority: 3,
                        personalityMessage: "You're building such great habits! Every workout counts toward your goals."
                    ),
                    ProgressRecommendation(
                        type: .intensity,
                        title: "Ready for Progressive Overload",
                        description: "Your consistency is excellent! Time to increase weights or add more challenging exercises.",
                        priority: 3,
                        personalityMessage: "You've proven you're ready for the next level. I believe in your strength!"
                    ),
                    ProgressRecommendation(
                        type: .variety,
                        title: "Add Exercise Variety",
                        description: "Try incorporating new exercises to challenge different muscle groups and prevent plateaus.",
                        priority: 2,
                        personalityMessage: "Variety keeps your workouts exciting and challenges your body in new ways!"
                    )
                ],
                personality: .supportive
            )
            
            CompactRecommendationsView(
                recommendations: [
                    ProgressRecommendation(
                        type: .recovery,
                        title: "Focus on Recovery",
                        description: "Make sure you're getting adequate rest and nutrition between workouts.",
                        priority: 2,
                        personalityMessage: "Rest is when your muscles grow stronger!"
                    )
                ],
                personality: .zenMaster
            )
        }
        .padding(.vertical)
    }
    .background(Color(.systemGroupedBackground))
}
