import SwiftUI

/// A circular rest timer component with countdown display
struct RestTimerView: View {
    let totalTime: TimeInterval
    let remainingTime: TimeInterval
    let isActive: Bool
    let onSkip: () -> Void
    
    private var progress: Double {
        guard totalTime > 0 else { return 0 }
        return 1.0 - (remainingTime / totalTime)
    }
    
    private var progressColor: Color {
        if remainingTime <= 10 {
            return .red
        } else if remainingTime <= 30 {
            return .orange
        } else {
            return .blue
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Timer Circle
            ZStack {
                // Background circle
                Circle()
                    .stroke(progressColor.opacity(0.2), lineWidth: 8)
                    .frame(width: 200, height: 200)
                
                // Progress circle
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        progressColor,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: progress)
                
                // Time display
                VStack(spacing: 4) {
                    Text(formatTime(remainingTime))
                        .font(.system(size: 36, weight: .bold, design: .monospaced))
                        .foregroundColor(progressColor)
                    
                    Text("remaining")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Rest Timer Status
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "clock.fill")
                        .foregroundColor(progressColor)
                    Text("Rest Time")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                Text("Take a break and prepare for your next set")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // Action Buttons
            HStack(spacing: 20) {
                // Skip Rest Button
                Button(action: onSkip) {
                    HStack(spacing: 8) {
                        Image(systemName: "forward.fill")
                        Text("Skip Rest")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                }
                .disabled(!isActive)
                .opacity(isActive ? 1.0 : 0.6)
            }
            .padding(.horizontal)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .padding()
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%01d:%02d", minutes, seconds)
    }
}

/// Compact rest timer for display in workout view
struct CompactRestTimerView: View {
    let remainingTime: TimeInterval
    let isActive: Bool
    let onSkip: () -> Void
    
    private var progressColor: Color {
        if remainingTime <= 10 {
            return .red
        } else if remainingTime <= 30 {
            return .orange
        } else {
            return .blue
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Timer Icon
            ZStack {
                Circle()
                    .fill(progressColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: "clock.fill")
                    .font(.system(size: 20))
                    .foregroundColor(progressColor)
            }
            
            // Time and Label
            VStack(alignment: .leading, spacing: 2) {
                Text(formatTime(remainingTime))
                    .font(.system(size: 18, weight: .semibold, design: .monospaced))
                    .foregroundColor(progressColor)
                
                Text("Rest time remaining")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Skip Button
            Button("Skip", action: onSkip)
                .font(.headline)
                .foregroundColor(.blue)
                .disabled(!isActive)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .stroke(progressColor.opacity(0.3), lineWidth: 1)
        )
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%01d:%02d", minutes, seconds)
    }
}

/// Rest timer completion view
struct RestCompleteView: View {
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            // Success Animation
            ZStack {
                Circle()
                    .fill(.green.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                    .scaleEffect(1.0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: true)
            }
            
            // Message
            VStack(spacing: 8) {
                Text("Rest Complete!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("Ready for your next set?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            // Continue Button
            Button(action: onContinue) {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                    Text("Continue Workout")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [.green, .green.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .padding()
    }
}

#Preview("Rest Timer") {
    RestTimerView(
        totalTime: 90,
        remainingTime: 45,
        isActive: true,
        onSkip: {}
    )
}

#Preview("Compact Timer") {
    CompactRestTimerView(
        remainingTime: 30,
        isActive: true,
        onSkip: {}
    )
    .padding()
}

#Preview("Rest Complete") {
    RestCompleteView(onContinue: {})
}
