//
//  farmApp.swift
//  farm
//
//  Created by 嚻 Hinaw on 2026/4/12.
//

import SwiftUI
import SwiftData

@main
struct farmApp: App {
    @State private var importPayload: AbilitySharePayload?

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            UserSettings.self,
            Ability.self,
            AbilityTag.self,
            AbilityComponent.self,
        ])
        let cloud = ModelConfiguration(schema: schema, cloudKitDatabase: .automatic)
        do {
            return try ModelContainer(for: schema, configurations: [cloud])
        } catch {
            let local = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
            do {
                return try ModelContainer(for: schema, configurations: [local])
            } catch {
                fatalError("Could not create ModelContainer: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView(importPayload: $importPayload)
                .onOpenURL { url in
                    if let payload = try? AbilitySharePayload.parse(url: url) {
                        importPayload = payload
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
