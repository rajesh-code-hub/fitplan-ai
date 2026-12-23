//
//  PlanRepository.swift
//  FitPlanAI
//
//  SwiftData access for saved workout plans. ViewModels read `plans`
//  (observable), so a plan saved from AI Coach shows up in the Workout tab.
//

import Foundation
import Observation
import SwiftData
import os

@MainActor
@Observable
final class PlanRepository {
    private(set) var plans: [WorkoutPlan] = []

    private let logger = Logger(subsystem: "FitPlanAI", category: "PlanRepository")
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    init(container: ModelContainer) {
        self.container = container
        refresh()
    }

    func refresh() {
        do {
            plans = try context.fetch(FetchDescriptor<SavedWorkout>()).map { $0.toWorkoutPlan() }
        } catch {
            logger.error("Fetch failed: \(error.localizedDescription)")
            plans = []
        }
    }

    // MARK: Mutations

    func add(_ plan: WorkoutPlan) {
        context.insert(SavedWorkout(workoutPlan: plan))
        persist()
    }

    func delete(_ plan: WorkoutPlan) {
        let id = plan.id
        let descriptor = FetchDescriptor<SavedWorkout>(predicate: #Predicate { $0.id == id })
        do {
            guard let saved = try context.fetch(descriptor).first else { return }
            context.delete(saved)
            persist()
        } catch {
            logger.error("Delete failed: \(error.localizedDescription)")
        }
    }

    private func persist() {
        do {
            try context.save()
        } catch {
            logger.error("Save failed: \(error.localizedDescription)")
        }
        refresh()
    }
}
