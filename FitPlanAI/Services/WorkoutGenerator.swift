//
//  WorkoutGenerator.swift
//  FitPlanAI
//
//  Generates a structured `Workout` with Apple's on-device model.
//

import Foundation
import FoundationModels
import Observation
import os

@MainActor
@Observable
final class WorkoutGenerator {
    enum State {
        case idle
        case loading
        case ready(Workout)
        case failed(String)
    }

    private(set) var state: State = .idle
    private(set) var unavailableMessage: String?

    private let logger = Logger(subsystem: "FitPlanAI", category: "WorkoutGenerator")

    private let instructions = """
    You are a certified personal trainer inside a fitness app.
    Create safe, realistic workouts that match the user's request exactly:
    respect their time, equipment, and any injuries or limits they mention.
    Before planning, call getRecentWorkouts and avoid repeating the same muscle groups two days in a row.
    If the user mentions pain or an injury, choose gentle alternatives and say in the coach note
    that they should check with a professional. Never give medical diagnoses.
    """

    /// Always check availability: the model needs a supported device with Apple Intelligence turned on.
    func checkAvailability() {
        switch SystemLanguageModel.default.availability {
        case .available:
            unavailableMessage = nil
        case .unavailable(let reason):
            switch reason {
            case .deviceNotEligible:
                unavailableMessage = "This device doesn't support Apple Intelligence."
            case .appleIntelligenceNotEnabled:
                unavailableMessage = "Turn on Apple Intelligence in Settings to use AI workouts."
            case .modelNotReady:
                unavailableMessage = "The on-device model is still downloading. Try again soon."
            @unknown default:
                unavailableMessage = "The on-device model isn't available right now."
            }
        }
    }

    /// - Parameter history: the user's logged sessions, exposed to the model through `RecentWorkoutsTool`.
    func generate(from prompt: String, history: WorkoutHistory) async {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        state = .loading

        let session = LanguageModelSession(
            tools: [RecentWorkoutsTool(history: history)],
            instructions: instructions
        )

        do {
            let response = try await session.respond(to: trimmed, generating: Workout.self)
            state = .ready(response.content)
        } catch let error as LanguageModelSession.GenerationError {
            switch error {
            case .guardrailViolation:
                state = .failed("I can't help with that request. Try describing a workout instead.")
            case .exceededContextWindowSize:
                state = .failed("That request is too long. Please shorten it.")
            default:
                state = .failed("Couldn't generate a workout. Please try again.")
            }
        } catch {
            logger.error("Generation failed: \(error.localizedDescription)")
            state = .failed("Something went wrong. Please try again.")
        }
    }
}
