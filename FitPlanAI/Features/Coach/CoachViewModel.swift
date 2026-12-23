//
//  CoachViewModel.swift
//  FitPlanAI
//
//  AI Coach tab: turns a prompt into a plan using the on-device model,
//  grounded in the user's saved sessions.
//

import Foundation
import Observation

struct PromptSuggestion: Hashable {
    let icon: String
    let title: String
}

/// `WorkoutGenerator.State` without payloads, so views can react to changes.
enum GenerationPhase: Equatable {
    case idle, loading, ready, failed
}

@MainActor
@Observable
final class CoachViewModel {
    private let generator: WorkoutGenerator
    private let repository: SessionRepository
    private let planRepository: PlanRepository
    private let router: AppRouter

    private(set) var workoutPlan: WorkoutPlan?
    var prompt = ""

    let suggestions: [PromptSuggestion] = [
        PromptSuggestion(icon: "house.fill", title: "20 min at home, no equipment, sore legs"),
        PromptSuggestion(icon: "dumbbell.fill", title: "Upper body, dumbbells only, 30 minutes"),
        PromptSuggestion(icon: "figure.flexibility", title: "Quick desk-break stretch routine")
    ]

    init(dependencies: AppDependencies) {
        generator = dependencies.generator
        repository = dependencies.repository
        planRepository = dependencies.planRepository
        router = dependencies.router
    }

    // MARK: State

    var unavailableMessage: String? { generator.unavailableMessage }

    var phase: GenerationPhase {
        switch generator.state {
        case .idle: .idle
        case .loading: .loading
        case .ready: .ready
        case .failed: .failed
        }
    }

    var isGenerating: Bool { phase == .loading }

    var errorMessage: String? {
        if case .failed(let message) = generator.state { return message }
        return nil
    }

    private var trimmedPrompt: String { prompt.trimmingCharacters(in: .whitespacesAndNewlines) }

    var canGenerate: Bool {
        !trimmedPrompt.isEmpty && unavailableMessage == nil && !isGenerating
    }

    // MARK: Intents

    func checkAvailability() {
        generator.checkAvailability()
    }

    func selectSuggestion(_ suggestion: PromptSuggestion) {
        prompt = suggestion.title
    }

    func generatePlan() async {
        guard canGenerate else { return }
        let history = WorkoutStats(sessions: repository.sessions).history
        await generator.generate(from: trimmedPrompt, history: history)
        if case .ready(let workout) = generator.state {
            workoutPlan = WorkoutPlan(workout)
        }
    }

    /// Saves the plan, clears the form for next time and opens the Workout tab.
    func usePlan() {
        guard let workoutPlan else { return }
        planRepository.add(workoutPlan)
        self.workoutPlan = nil
        prompt = ""
        router.show(.workout)
    }
}
