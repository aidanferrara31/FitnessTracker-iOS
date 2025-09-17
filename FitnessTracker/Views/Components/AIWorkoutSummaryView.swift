import SwiftUI

/// Component for displaying AI-generated workout summaries and feedback
struct AIWorkoutSummaryView: View {
    let summary: AIWorkoutSummary
    @State private var expandedSections: Set<SummarySection> = []
    @State private var showingFullAnalysis = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            SummaryHeaderView(summary: summary)
            
            // Main Content
            ScrollView {
                VStack(spacing: 20) {
                    // Overall Rating
                    OverallRatingView(rating: summary.overallRating)
                    
                    // Primary Feedback
                    PrimaryFeedbackView(
                        feedback: summary.primaryFeedback,
                        personality: summary.personalityUsed
                    )
                    
                    // Expandable Sections
                    LazyVStack(spacing: 16) {
                        ExpandableSection(
                            title: "Strengths Identified",
                            icon: "star.fill",
                            color: .green,
                            content: summary.strengthsIdentified,
                            isExpanded: expandedSections.contains(.strengths)
                        ) {
                            toggleSection(.strengths)
                        }
                        
                        ExpandableSection(
                            title: "Areas for Growth",
                            icon: "arrow.up.circle.fill",
                            color: .orange,
                            content: summary.areasForImprovement,
                            isExpanded: expandedSections.contains(.improvements)
                        ) {
                            toggleSection(.improvements)
                        }
                        
                        ExpandableSection(
                            title: "Next Workout Recommendations",
                            icon: "lightbulb.fill",
                            color: .blue,
                            content: summary.nextWorkoutRecommendations,
                            isExpanded: expandedSections.contains(.recommendations)
                        ) {
                            toggleSection(.recommendations)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Motivational Message
                    MotivationalMessageSection(
                        message: summary.motivationalMessage,
                        personality: summary.personalityUsed
                    )
                    
                    // Full Analysis Button
                    Button(action: { showingFullAnalysis = true }) {
                        HStack {
                            Image(systemName: "doc.text.magnifyingglass")
                            Text("View Detailed Analysis")
                        }
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.blue.opacity(0.1))
                        )
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showingFullAnalysis) {
            DetailedAnalysisView(summary: summary)
        }
    }
    
    private func toggleSection(_ section: SummarySection) {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            if expandedSections.contains(section) {
                expandedSections.remove(section)
            } else {
                expandedSections.insert(section)
            }
        }
    }
}

// MARK: - Summary Header View

private struct SummaryHeaderView: View {
    let summary: AIWorkoutSummary
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                CoachAvatarView(personality: summary.personalityUsed, size: 50)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Workout Summary")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("By \(summary.personalityUsed.displayName)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(summary.generatedAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(summary.generatedAt, style: .time)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            Divider()
                .padding(.horizontal, 20)
        }
        .background(Color(.systemBackground))
    }
}

// MARK: - Overall Rating View

private struct OverallRatingView: View {
    let rating: Double
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Overall Performance")
                .font(.headline)
                .fontWeight(.semibold)
            
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 8)
                    .frame(width: 100, height: 100)
                
                Circle()
                    .trim(from: 0, to: rating)
                    .stroke(LinearGradient(gradient: Gradient(colors: [ratingColor, ratingColor.opacity(0.8)]), startPoint: .topLeading, endPoint: .bottomTrailing), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 1.0, dampingFraction: 0.8), value: rating)
                
                VStack(spacing: 2) {
                    Text("\(Int(rating * 100))")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(ratingColor)
                    
                    Text("SCORE")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(ratingDescription)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(ratingColor)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 20)
    }
    
    private var ratingColor: Color {
        switch rating {
        case 0.8...:
            return .green
        case 0.6..<0.8:
            return .orange
        default:
            return .red
        }
    }
    
    private var ratingDescription: String {
        switch rating {
        case 0.9...:
            return "Excellent"
        case 0.8..<0.9:
            return "Great"
        case 0.7..<0.8:
            return "Good"
        case 0.6..<0.7:
            return "Fair"
        default:
            return "Needs Work"
        }
    }
}

// MARK: - Primary Feedback View

private struct PrimaryFeedbackView: View {
    let feedback: String
    let personality: AICoachPersonality
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "message.badge.filled.fill")
                    .foregroundColor(.blue)
                
                Text("Coach's Main Feedback")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Text(feedback)
                .font(.body)
                .lineSpacing(4)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(personalityColor.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(personalityColor.opacity(0.3), lineWidth: 1)
                        )
                )
        }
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

// MARK: - Expandable Section

private struct ExpandableSection: View {
    let title: String
    let icon: String
    let color: Color
    let content: [String]
    let isExpanded: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: onTap) {
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .frame(width: 24)
                    
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isExpanded)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // Content
            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(content.enumerated()), id: \.offset) { index, item in
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(color)
                                .frame(width: 6, height: 6)
                                .padding(.top, 8)
                            
                            Text(item)
                                .font(.subheadline)
                                .lineSpacing(2)
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.05))
                )
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.95, anchor: .top)),
                    removal: .opacity.combined(with: .scale(scale: 0.95, anchor: .top))
                ))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Motivational Message Section

private struct MotivationalMessageSection: View {
    let message: String
    let personality: AICoachPersonality
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                CoachAvatarView(personality: personality, size: 32)
                
                Text("Motivational Message")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Text(message)
                .font(.body)
                .italic()
                .lineSpacing(4)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(personalityGradient.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(personalityGradient, lineWidth: 1)
                        )
                )
        }
        .padding(.horizontal, 20)
    }
    
    private var personalityGradient: LinearGradient {
        let color = switch personality {
        case .supportive: Color.green
        case .drillSergeant: Color.red
        case .dataAnalyst: Color.blue
        case .zenMaster: Color.purple
        }
        
        return LinearGradient(
            gradient: Gradient(colors: [color, color.opacity(0.7)]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

// MARK: - Detailed Analysis View

private struct DetailedAnalysisView: View {
    let summary: AIWorkoutSummary
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            CoachAvatarView(personality: summary.personalityUsed, size: 60)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Detailed Analysis")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Text("Generated by \(summary.personalityUsed.displayName)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        
                        Text("Session: \(summary.sessionId.uuidString.prefix(8).uppercased())")
                            .font(.caption)
                            .monospaced()
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // Detailed Analysis Text
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Full Analysis Report")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(summary.detailedAnalysis)
                            .font(.body)
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    Divider()
                    
                    // Metadata
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Report Details")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            MetadataRow(label: "Generated At", value: DateFormatter.detailedFormatter.string(from: summary.generatedAt))
                            MetadataRow(label: "AI Personality", value: summary.personalityUsed.displayName)
                            MetadataRow(label: "Overall Score", value: "\(Int(summary.overallRating * 100))/100")
                            MetadataRow(label: "Session ID", value: summary.sessionId.uuidString)
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle("Analysis Report")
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
}

// MARK: - Metadata Row

private struct MetadataRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .monospaced(label == "Session ID")
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Supporting Types

private enum SummarySection: CaseIterable {
    case strengths
    case improvements
    case recommendations
}

// MARK: - Extensions

private extension DateFormatter {
    static let detailedFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

// MARK: - Preview

#Preview {
    AIWorkoutSummaryView(
        summary: AIWorkoutSummary(
            sessionId: UUID(),
            personalityUsed: .supportive,
            overallRating: 0.85,
            primaryFeedback: "Amazing work today! You completed 5 exercises in 42 minutes. Your effort is truly inspiring! 🌟",
            detailedAnalysis: "Workout Analysis:\n\nStrengths:\n• Excellent workout completion\n• Good muscle group variety\n\nAreas for Growth:\n• Consider longer rest periods\n\nKey Metrics:\n• Completion Rate: 100%\n• Consistency Score: 85%\n• Muscle Groups Targeted: 4",
            strengthsIdentified: ["Excellent workout completion", "Good muscle group variety", "Consistent set completion"],
            areasForImprovement: ["Consider longer rest periods", "Focus on form quality"],
            nextWorkoutRecommendations: ["Ready for increased intensity", "Add exercises targeting different muscle groups"],
            motivationalMessage: "You've proven you're ready for the next level. I believe in your strength!",
            generatedAt: Date()
        )
    )
}
