//
//  WorkoutViewModel.swift
//  FitPlanAI
//
//  Workout tab: plan preview → hands-free session → summary.
//  Wraps WorkoutSessionEngine and exposes view-ready state and intents.
//

import Foundation
import Observation

enum SessionPhaseKind: Equatable {
    case getReady, work, rest
}

@MainActor
@Observable
final class WorkoutViewModel {
    private let engine: WorkoutSessionEngine
    private let router: AppRouter

    /// Drives the "End this workout?" confirmation dialog.
    var isEndConfirmationPresented = false
    @ObservationIgnored private var resumeAfterDialog = false
    let plan: WorkoutPlan

    init(dependencies: AppDependencies, plan: WorkoutPlan) {
        engine = WorkoutSessionEngine()
        router = dependencies.router
        self.plan = plan
        engine.onFinish = { [repository = dependencies.repository] log in
            repository.add(log)
        }
    }

    // MARK: Setup state

    var status: WorkoutSessionEngine.Status { engine.status }
    var canStart: Bool { !plan.exercises.isEmpty }

    func startWorkout() {
        guard canStart else { return }
        engine.start(plan: plan)
    }

    func openCoach() {
        router.show(.coach)
    }

    // MARK: Live session state

    var planTitle: String { engine.plan?.title ?? "Workout" }
    var isPaused: Bool { engine.isPaused }
    var stepIndex: Int { engine.stepIndex }
    var remaining: TimeInterval { engine.remaining }
    var stepProgress: Double { engine.stepProgress }
    var overallProgress: Double { engine.overallProgress }
    var setsCompleted: Int { engine.setsCompleted }
    var totalSets: Int { engine.totalSets }
    var exerciseCount: Int { engine.plan?.exercises.count ?? 0 }
    var currentPhase: WorkoutSessionEngine.Phase? { engine.currentStep?.phase }
    var nextWorkStep: (exercise: PlanExercise, set: Int)? { engine.nextWorkStep }

    func exercise(at index: Int) -> PlanExercise? { engine.exercise(at: index) }

    var phaseKind: SessionPhaseKind {
        switch currentPhase {
        case .work: .work
        case .rest: .rest
        default: .getReady
        }
    }

    var phaseCaption: String {
        if engine.isPaused { return "Paused" }
        switch phaseKind {
        case .getReady: return "Get ready"
        case .work: return "Work"
        case .rest: return "Rest"
        }
    }

    func back() {
        router.pop()
    }

    // MARK: Controls

    func togglePause() {
        engine.togglePause()
    }

    /// Pauses while the user decides, so the timer doesn't run on behind the dialog.
    func requestEnd() {
        resumeAfterDialog = !engine.isPaused
        engine.pause()
        isEndConfirmationPresented = true
    }

    func confirmEnd() {
        resumeAfterDialog = false
        engine.end()
    }

    /// Called when the dialog closes; resumes if the user kept going.
    func endDialogDismissed() {
        if resumeAfterDialog, engine.isPaused {
            engine.resume()
        }
        resumeAfterDialog = false
    }

    // MARK: Summary

    func finishSummary() {
        engine.reset()
        router.pop()
    }

    func viewLogs() {
        engine.reset()
        router.show(.logs)
    }
}
