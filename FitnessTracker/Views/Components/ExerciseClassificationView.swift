import SwiftUI

/// View component for displaying AI exercise classification results
struct ExerciseClassificationView: View {
    let classification: ExerciseClassification
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with confidence indicator
            HStack {
                Label("AI Classification", systemImage: "brain.head.profile")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                ConfidenceBadge(confidence: classification.confidence)
            }
            
            if isExpanded {
                // Detailed classification information
                VStack(alignment: .leading, spacing: 16) {
                    // Muscle Groups Section
                    ClassificationMuscleGroupsSection(classification: classification)
                    
                    // Exercise Type and Difficulty
                    HStack {
                        ExerciseTypeTag(type: classification.exerciseType)
                        DifficultyTag(difficulty: classification.suggestedDifficulty)
                    }
                    
                    // Equipment Section
                    if !classification.suggestedEquipment.isEmpty {
                        EquipmentSection(equipment: classification.suggestedEquipment)
                    }
                    
                    // AI Analysis
                    AIAnalysisSection(analysis: classification.analysis)
                }
                .padding(.top, 8)
            } else {
                // Condensed view
                HStack {
                    Text(classification.primaryMuscleGroups.map { $0.displayName }.joined(separator: ", "))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    ExerciseTypeTag(type: classification.exerciseType)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.3)) {
                isExpanded.toggle()
            }
        }
    }
}

/// Confidence badge showing classification accuracy
struct ConfidenceBadge: View {
    let confidence: Double
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: confidenceIcon)
                .font(.caption)
            Text(confidenceText)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(confidenceColor)
        .foregroundColor(confidenceTextColor)
        .cornerRadius(8)
    }
    
    private var confidenceIcon: String {
        switch confidence {
        case 0.8...1.0: return "checkmark.circle.fill"
        case 0.6..<0.8: return "checkmark.circle"
        case 0.4..<0.6: return "questionmark.circle"
        default: return "exclamationmark.circle"
        }
    }
    
    private var confidenceText: String {
        switch confidence {
        case 0.9...1.0: return "Very High"
        case 0.8..<0.9: return "High"
        case 0.6..<0.8: return "Moderate"
        case 0.4..<0.6: return "Low"
        default: return "Very Low"
        }
    }
    
    private var confidenceColor: Color {
        switch confidence {
        case 0.8...1.0: return .green.opacity(0.2)
        case 0.6..<0.8: return .blue.opacity(0.2)
        case 0.4..<0.6: return .orange.opacity(0.2)
        default: return .red.opacity(0.2)
        }
    }
    
    private var confidenceTextColor: Color {
        switch confidence {
        case 0.8...1.0: return .green
        case 0.6..<0.8: return .blue
        case 0.4..<0.6: return .orange
        default: return .red
        }
    }
}

/// Section displaying muscle groups from classification
struct ClassificationMuscleGroupsSection: View {
    let classification: ExerciseClassification
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Primary Muscles
            if !classification.primaryMuscleGroups.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Primary Muscles")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    ClassificationFlowLayout {
                        ForEach(classification.primaryMuscleGroups, id: \.self) { muscle in
                            MuscleGroupTag(muscle: muscle, isPrimary: true)
                        }
                    }
                }
            }
            
            // Secondary Muscles
            if !classification.secondaryMuscleGroups.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Secondary Muscles")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    ClassificationFlowLayout {
                        ForEach(classification.secondaryMuscleGroups, id: \.self) { muscle in
                            MuscleGroupTag(muscle: muscle, isPrimary: false)
                        }
                    }
                }
            }
        }
    }
}

/// Tag for displaying muscle groups
struct MuscleGroupTag: View {
    let muscle: MuscleGroup
    let isPrimary: Bool
    
    var body: some View {
        Text(muscle.displayName)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(isPrimary ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2))
            .foregroundColor(isPrimary ? .blue : .secondary)
            .cornerRadius(6)
    }
}

/// Tag for displaying exercise type
struct ExerciseTypeTag: View {
    let type: ExerciseType
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: typeIcon)
                .font(.caption)
            Text(type.displayName)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(typeColor)
        .foregroundColor(typeTextColor)
        .cornerRadius(6)
    }
    
    private var typeIcon: String {
        switch type {
        case .strength: return "dumbbell"
        case .cardio: return "heart.fill"
        case .flexibility: return "leaf.fill"
        case .balance: return "scale.3d"
        case .plyometric: return "bolt.fill"
        case .power: return "flame.fill"
        case .endurance: return "timer"
        }
    }
    
    private var typeColor: Color {
        switch type {
        case .strength: return .blue.opacity(0.2)
        case .cardio: return .red.opacity(0.2)
        case .flexibility: return .green.opacity(0.2)
        case .balance: return .purple.opacity(0.2)
        case .plyometric: return .orange.opacity(0.2)
        case .power: return .pink.opacity(0.2)
        case .endurance: return .cyan.opacity(0.2)
        }
    }
    
    private var typeTextColor: Color {
        switch type {
        case .strength: return .blue
        case .cardio: return .red
        case .flexibility: return .green
        case .balance: return .purple
        case .plyometric: return .orange
        case .power: return .pink
        case .endurance: return .cyan
        }
    }
}

/// Tag for displaying difficulty level
struct DifficultyTag: View {
    let difficulty: DifficultyLevel
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: difficultyIcon)
                .font(.caption)
            Text(difficulty.displayName)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(difficultyColor)
        .foregroundColor(difficultyTextColor)
        .cornerRadius(6)
    }
    
    private var difficultyIcon: String {
        switch difficulty {
        case .beginner: return "1.circle.fill"
        case .intermediate: return "2.circle.fill"
        case .advanced: return "3.circle.fill"
        case .expert: return "crown.fill"
        }
    }
    
    private var difficultyColor: Color {
        switch difficulty {
        case .beginner: return .green.opacity(0.2)
        case .intermediate: return .blue.opacity(0.2)
        case .advanced: return .orange.opacity(0.2)
        case .expert: return .red.opacity(0.2)
        }
    }
    
    private var difficultyTextColor: Color {
        switch difficulty {
        case .beginner: return .green
        case .intermediate: return .blue
        case .advanced: return .orange
        case .expert: return .red
        }
    }
}

/// Section for displaying equipment requirements
struct EquipmentSection: View {
    let equipment: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Equipment")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            ClassificationFlowLayout {
                ForEach(equipment, id: \.self) { item in
                    Text(item)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.secondary)
                        .cornerRadius(6)
                }
            }
        }
    }
}

/// Section for displaying AI analysis
struct AIAnalysisSection: View {
    let analysis: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.caption)
                    .foregroundColor(.blue)
                Text("AI Analysis")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            
            Text(analysis)
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(8)
        .background(Color.blue.opacity(0.05))
        .cornerRadius(8)
    }
}

/// Flow layout for wrapping tags in classification view
struct ClassificationFlowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions(),
            subviews: subviews
        )
        return result.bounds
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions(),
            subviews: subviews
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX,
                                    y: bounds.minY + result.frames[index].minY),
                         proposal: ProposedViewSize(result.frames[index].size))
        }
    }
    
    struct FlowResult {
        var bounds = CGSize.zero
        var frames: [CGRect] = []
        
        init(in maxSize: CGSize, subviews: Subviews) {
            var origin = CGPoint.zero
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if origin.x + size.width > maxSize.width, origin.x > 0 {
                    origin.x = 0
                    origin.y += lineHeight + 4
                    lineHeight = 0
                }
                
                frames.append(CGRect(origin: origin, size: size))
                origin.x += size.width + 4
                lineHeight = max(lineHeight, size.height)
            }
            
            bounds = CGSize(width: maxSize.width, height: origin.y + lineHeight)
        }
    }
}

#Preview {
    let sampleClassification = ExerciseClassification(
        confidence: 0.92,
        primaryMuscleGroups: [.chest, .triceps],
        secondaryMuscleGroups: [.shoulders],
        exerciseType: .strength,
        suggestedDifficulty: .intermediate,
        suggestedEquipment: ["Dumbbells", "Bench"],
        analysis: "This strength exercise primarily targets the chest and triceps with secondary involvement of the shoulders. Great for building upper body strength and muscle mass."
    )
    
    ExerciseClassificationView(classification: sampleClassification)
        .padding()
}
