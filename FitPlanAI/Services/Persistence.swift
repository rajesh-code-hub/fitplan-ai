//
//  Persistence.swift
//  FitPlanAI
//
//  Creates the SwiftData container shared by every repository.
//

import SwiftData

enum Persistence {
    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: SessionLog.self, SavedWorkout.self, configurations: configuration)
        } catch {
            fatalError("Could not create SwiftData container: \(error)")
        }
    }
}
