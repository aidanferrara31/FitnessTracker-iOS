import SwiftUI

/// Welcome screen for the onboarding process
struct OnboardingWelcomeView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var animateWelcome = false
    @State private var animateFeatures = false
    
    let onContinue: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                // Header Section
                VStack(spacing: 24) {
                    // App Icon and Welcome
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .frame(width: 120, height: 120)
                                .scaleEffect(animateWelcome ? 1.0 : 0.8)
                                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: animateWelcome)
                            
                            Image(systemName: "figure.strengthtraining.traditional")
                                .font(.system(size: 50, weight: .medium))
                                .foregroundColor(.white)
                                .opacity(animateWelcome ? 1.0 : 0.0)
                                .animation(.easeInOut(duration: 0.6).delay(0.5), value: animateWelcome)
                        }
                        
                        VStack(spacing: 8) {
                            Text("Welcome to")
                                .font(.title2)
                                .foregroundColor(.secondary)
                                .opacity(animateWelcome ? 1.0 : 0.0)
                                .animation(.easeInOut(duration: 0.6).delay(0.8), value: animateWelcome)
                            
                            Text("FitnessTracker")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundStyle(LinearGradient(
                                    gradient: Gradient(colors: [.blue, .purple]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .opacity(animateWelcome ? 1.0 : 0.0)
                                .animation(.easeInOut(duration: 0.6).delay(1.0), value: animateWelcome)
                        }
                    }
                    
                    Text("Your personal AI-powered fitness companion")
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .opacity(animateWelcome ? 1.0 : 0.0)
                        .animation(.easeInOut(duration: 0.6).delay(1.2), value: animateWelcome)
                }
                .padding(.top, 20)
                
                // Features Section
                VStack(spacing: 24) {
                    ForEach(Array(features.enumerated()), id: \.offset) { index, feature in
                        FeatureCard(
                            icon: feature.icon,
                            title: feature.title,
                            description: feature.description,
                            color: feature.color
                        )
                        .opacity(animateFeatures ? 1.0 : 0.0)
                        .offset(y: animateFeatures ? 0 : 30)
                        .animation(
                            .spring(response: 0.6, dampingFraction: 0.8)
                                .delay(1.5 + Double(index) * 0.2),
                            value: animateFeatures
                        )
                    }
                }
                
                // Continue Button
                Button(action: onContinue) {
                    HStack(spacing: 12) {
                        Text("Get Started")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Image(systemName: "arrow.right")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .opacity(animateFeatures ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.6).delay(2.5), value: animateFeatures)
                
                // Privacy Note
                Text("We respect your privacy. Your data stays on your device.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .opacity(animateFeatures ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.6).delay(2.7), value: animateFeatures)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .onAppear {
            animateWelcome = true
            animateFeatures = true
        }
    }
    
    // MARK: - Features Data
    
    private var features: [WelcomeFeature] {
        [
            WelcomeFeature(
                icon: "brain.head.profile",
                title: "AI Coach",
                description: "Personalized coaching that adapts to your style and goals",
                color: .blue
            ),
            WelcomeFeature(
                icon: "chart.line.uptrend.xyaxis",
                title: "Smart Analytics",
                description: "Track your progress with detailed insights and achievements",
                color: .green
            ),
            WelcomeFeature(
                icon: "dumbbell.fill",
                title: "Custom Workouts",
                description: "Build and track workouts tailored to your equipment and goals",
                color: .orange
            ),
            WelcomeFeature(
                icon: "target",
                title: "Goal Tracking",
                description: "Set and achieve your fitness goals with intelligent guidance",
                color: .purple
            )
        ]
    }
}

// MARK: - Feature Card

private struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 56, height: 56)
                
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Supporting Types

private struct WelcomeFeature {
    let icon: String
    let title: String
    let description: String
    let color: Color
}

// MARK: - Preview

#Preview {
    OnboardingWelcomeView {
        print("Continue tapped")
    }
}
