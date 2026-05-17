//
//  ListKitApp.swift
//  ListKit
//
//  Created by Joel Sene on 16/05/26.
//

import SwiftUI
import CoreData

@main
struct ListKitApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
