//
//  AppDependencies.swift
//  FitPlanAI
//
//  Builds and wires the shared services once. ViewModels receive the
//  services they need from here (dependency injection, no globals).
//

import SwiftData

@MainActor
final class AppDependencies {
    let repository: SessionRepository
    let planRepository: PlanRepository
    let generator = WorkoutGenerator()
    let router = AppRouter()

    init(container: ModelContainer) {
        repository = SessionRepository(container: container)
        planRepository = PlanRepository(container: container)
    }

    /// In-memory services filled with sample data, for previews.
    static func preview() -> AppDependencies {
        let dependencies = AppDependencies(container: Persistence.makeContainer(inMemory: true))
        dependencies.repository.addSampleSessions()
        dependencies.planRepository.add(.sample)
        return dependencies
    }
}
