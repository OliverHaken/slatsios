//
//  Slats_100App.swift
//  Slats 100
//
//  Created by Oliver Haken on 11/20/26.
//

import SwiftUI
import CoreData

@main
struct Slats_100App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
