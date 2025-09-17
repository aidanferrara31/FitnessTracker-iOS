import SwiftUI

/// Root view that manages the app flow between onboarding and main content
struct AppRootView: View {
    @Environment(OnboardingService.self) private var onboardingService
    @State private var showOnboarding = false
    
    var body: some View {
        Group {
            if showOnboarding {
                OnboardingCoordinatorView {
                    // Onboarding completed
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showOnboarding = false
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
            } else {
                ContentView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .leading)
                    ))
            }
        }
        .onAppear {
            checkOnboardingStatus()
        }
    }
    
    // MARK: - Helper Methods
    
    private func checkOnboardingStatus() {
        showOnboarding = onboardingService.shouldShowOnboarding()
        
        if showOnboarding {
            onboardingService.startOnboarding()
        }
    }
}

// MARK: - Preview

#Preview {
    AppRootView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
