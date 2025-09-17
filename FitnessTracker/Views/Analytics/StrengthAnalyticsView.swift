import SwiftUI

struct StrengthAnalyticsView: View {
    let analytics: StrengthProgressionAnalytics
    @State private var selectedSection: StrengthSection = .overview
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Section Picker
                sectionPicker
                
                // Section Content
                sectionContent
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
    
    private var sectionPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(StrengthSection.allCases, id: \.self) { section in
                    SectionButton(
                        section: section,
                        isSelected: selectedSection == section,
                        action: { selectedSection = section }
                    )
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    @ViewBuilder
    private var sectionContent: some View {
        switch selectedSection {
        case .overview:
            strengthOverview
        case .exercises:
            exerciseProgressions
        case .muscleGroups:
            muscleGroupAnalysis
        case .recommendations:
            progressionRecommendations
        }
    }
    
    private var strengthOverview: some View {
        VStack(spacing: 20) {
            // Overall Strength Gain Card
            overallStrengthCard
            
            // Quick Stats Grid
            strengthStatsGrid
            
            // Top Improvements
            topImprovements
        }
    }
    
    private var overallStrengthCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Overall Strength Gain")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            HStack(spacing: 20) {
                VStack {
                    Text(String(format: "%.1f%%", analytics.overallStrengthGain))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("Average Improvement")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    HStack {
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundColor(.green)
                        Text("\(analytics.improvingExercises.count) improving")
                            .font(.subheadline)
                    }
                    
                    HStack {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.orange)
                        Text("\(analytics.plateauExercises.count) plateaued")
                            .font(.subheadline)
                    }
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var strengthStatsGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
            StatCard(
                title: "Total Exercises",
                value: "\(analytics.exerciseProgressions.count)",
                icon: "list.bullet",
                color: .blue
            )
            
            StatCard(
                title: "Personal Records",
                value: "\(analytics.improvingExercises.count)",
                icon: "trophy.fill",
                color: .yellow
            )
        }
    }
    
    private var topImprovements: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Improvements")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                ForEach(analytics.improvingExercises.prefix(5), id: \.exerciseId) { exercise in
                    ExerciseProgressRow(exercise: exercise)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var exerciseProgressions: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Exercise Progressions")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: 12) {
                ForEach(analytics.exerciseProgressions, id: \.exerciseId) { exercise in
                    ExerciseDetailRow(exercise: exercise)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var muscleGroupAnalysis: some View {
        VStack(spacing: 20) {
            // Strongest Muscle Groups
            muscleGroupSection(
                title: "Strongest Muscle Groups",
                muscleGroups: analytics.strongestMuscleGroups,
                color: .green
            )
            
            // Areas for Improvement
            muscleGroupSection(
                title: "Areas for Improvement",
                muscleGroups: analytics.weekestMuscleGroups,
                color: .orange
            )
        }
    }
    
    private func muscleGroupSection(
        title: String,
        muscleGroups: [StrengthProgressionAnalytics.MuscleGroupStrength],
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                ForEach(muscleGroups, id: \.muscleGroup) { muscleStrength in
                    MuscleGroupStrengthRow(muscleStrength: muscleStrength, accentColor: color)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var progressionRecommendations: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Progression Recommendations")
                .font(.headline)
                .fontWeight(.semibold)
            
            if analytics.recommendedProgression.isEmpty {
                EmptyStrengthRecommendationsView()
            } else {
                VStack(spacing: 12) {
                    ForEach(analytics.recommendedProgression, id: \.exerciseId) { recommendation in
                        RecommendationRow(recommendation: recommendation)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Supporting Types and Views

enum StrengthSection: String, CaseIterable {
    case overview = "Overview"
    case exercises = "Exercises"
    case muscleGroups = "Muscle Groups"
    case recommendations = "Recommendations"
    
    var icon: String {
        switch self {
        case .overview: return "chart.bar.fill"
        case .exercises: return "list.bullet"
        case .muscleGroups: return "figure.strengthtraining.traditional"
        case .recommendations: return "lightbulb.fill"
        }
    }
}

struct SectionButton: View {
    let section: StrengthSection
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: section.icon)
                    .font(.caption)
                Text(section.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : .blue)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
            .cornerRadius(20)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ExerciseProgressRow: View {
    let exercise: StrengthProgressionAnalytics.ExerciseProgression
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(exercise.totalSessions) sessions")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                HStack {
                    Text("+\(String(format: "%.1f%%", exercise.gainPercentage))")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Image(systemName: "arrow.up")
                        .font(.caption)
                        .foregroundColor(.green)
                }
                
                Text("\(String(format: "%.0f", exercise.currentWeight)) lbs")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct ExerciseDetailRow: View {
    let exercise: StrengthProgressionAnalytics.ExerciseProgression
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(exercise.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                if exercise.plateau {
                    Text("PLATEAU")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            HStack(spacing: 20) {
                ProgressMetric(
                    title: "Starting",
                    value: "\(String(format: "%.0f", exercise.startingWeight)) lbs"
                )
                
                ProgressMetric(
                    title: "Current",
                    value: "\(String(format: "%.0f", exercise.currentWeight)) lbs"
                )
                
                ProgressMetric(
                    title: "Gain",
                    value: "+\(String(format: "%.1f%%", exercise.gainPercentage))"
                )
                
                Spacer()
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 4)
                        .cornerRadius(2)
                    
                    Rectangle()
                        .fill(exercise.plateau ? Color.orange : Color.green)
                        .frame(width: geometry.size.width * min(exercise.gainPercentage / 100, 1.0), height: 4)
                        .cornerRadius(2)
                }
            }
            .frame(height: 4)
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ProgressMetric: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
        }
    }
}

struct MuscleGroupStrengthRow: View {
    let muscleStrength: StrengthProgressionAnalytics.MuscleGroupStrength
    let accentColor: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(muscleStrength.muscleGroup.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(muscleStrength.strengthRating.displayName)
                    .font(.caption)
                    .foregroundColor(muscleStrength.strengthRating.color)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.0f", muscleStrength.totalVolume))
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(accentColor)
                
                Text("Total Volume")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct RecommendationRow: View {
    let recommendation: StrengthProgressionAnalytics.ProgressionRecommendation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(recommendation.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text(String(format: "%.0f%% confidence", recommendation.confidence * 100))
                    .font(.caption)
                    .foregroundColor(.blue)
            }
            
            HStack {
                Text("Current: \(String(format: "%.0f", recommendation.currentWeight)) lbs")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Image(systemName: "arrow.right")
                    .font(.caption)
                    .foregroundColor(.blue)
                
                Text("Recommended: \(String(format: "%.0f", recommendation.recommendedWeight)) lbs")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
                
                Spacer()
            }
            
            Text(recommendation.reason)
                .font(.caption)
                .foregroundColor(.secondary)
                .italic()
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct EmptyStrengthRecommendationsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "lightbulb")
                .font(.title2)
                .foregroundColor(.secondary)
            
            Text("No recommendations available")
                .font(.subheadline)
                .fontWeight(.medium)
            
            Text("Complete more workouts to get personalized progression recommendations")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    StrengthAnalyticsView(analytics: StrengthProgressionAnalytics(
        exerciseProgressions: [],
        overallStrengthGain: 15.5,
        strongestMuscleGroups: [],
        weekestMuscleGroups: [],
        plateauExercises: [],
        improvingExercises: [],
        recommendedProgression: []
    ))
}
