//
//  FitnessTrackerApp.swift
//  FitnessTracker
//
//  Created by Aidan Ferrara on 9/16/25.
//

import SwiftUI

@main
struct FitnessTrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
