import SwiftUI
import CoreData

@main
struct FitnessTrackerApp: App {
    let persistenceController = PersistenceController.shared
    let onboardingService = OnboardingService.shared
    
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environment(onboardingService)
                .onAppear {
                    // Generate sample data on first launch
                    persistenceController.generateSampleData()
                }
        }
    }
}
