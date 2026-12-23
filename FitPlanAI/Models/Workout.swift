//
//  Workout.swift
//  FitPlanAI
//

import FoundationModels

/// Guided generation: the model fills this Swift type directly,
/// so you never parse JSON or handle malformed output.
@Generable
struct Workout {
    @Guide(description: "A short, motivating title for the workout")
    var title: String

    @Guide(description: "Total workout length in minutes", .range(10...90))
    var durationMinutes: Int

    @Guide(description: "The exercises in order, including warm-up and cool-down", .count(4...8))
    var exercises: [Exercise]

    @Guide(description: "One or two sentences of coaching advice tailored to the request")
    var coachNote: String
}

@Generable
struct Exercise {
    @Guide(description: "Exercise name")
    var name: String

    @Guide(description: "Step-by-step instructions on how to perform the exercise with proper form", .count(2...4))
    var instructions: [String]

    @Guide(description: "Number of sets", .range(1...6))
    var sets: Int

    @Guide(description: "Reps or duration, for example '12' or '30 sec'")
    var reps: String

    @Guide(description: "set 0 if no rest is needed. Rest in seconds after finishing this exercise, before the next one starts. 0 means no rest. Use 0 for warm-up, cool-down, light exercises, and the last exercise", .range(0...120))
    var restSeconds: Int

    @Guide(description: "Equipment needed, or 'None'")
    var equipment: String
}
