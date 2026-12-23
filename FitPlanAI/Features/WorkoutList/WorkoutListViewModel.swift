//
//  WorkoutListViewModel.swift
//  FitPlanAI
//
//  Workout tab: saved plans, ready to start.
//

import Observation

@MainActor
@Observable
final class WorkoutListViewModel {
    private let planRepository: PlanRepository
    private let router: AppRouter

    init(dependencies: AppDependencies) {
        planRepository = dependencies.planRepository
        router = dependencies.router
    }

    var plans: [WorkoutPlan] { planRepository.plans }

    func open(_ plan: WorkoutPlan) {
        router.push(.workout(plan))
    }

    func delete(_ plan: WorkoutPlan) {
        planRepository.delete(plan)
    }
}
