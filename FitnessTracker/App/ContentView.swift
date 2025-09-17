import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Dashboard")
                }
                .tag(0)
            
            RoutinesView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Routines")
                }
                .tag(1)
            
            WorkoutTemplatesView()
                .tabItem {
                    Image(systemName: "doc.text.fill")
                    Text("Templates")
                }
                .tag(2)
            
            ExercisesView()
                .tabItem {
                    Image(systemName: "figure.strengthtraining.traditional")
                    Text("Exercises")
                }
                .tag(3)
            
            ProgressView()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Progress")
                }
                .tag(4)
            
            AICoachView()
                .tabItem {
                    Image(systemName: "brain.head.profile")
                    Text("AI Coach")
                }
                .tag(5)
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
