//
//  WorkoutPlan.swift
//  FitPlanAI
//
//  A persistable, timer-friendly version of a workout.
//  The AI's `Workout` (@Generable) is converted into this so it can be
//  saved, previewed and run by the session engine.
//

import Foundation

struct PlanExercise: Codable, Hashable, Identifiable {
    var id = UUID()
    var name: String
    var instruction: [String]
    var sets: Int
    var reps: String
    var restSeconds: Int
    var equipment: String

    /// Sets are never fewer than one, even if the model returns 0.
    var setCount: Int { max(sets, 1) }

    private var firstNumber: Int? {
        reps.split(whereSeparator: { !$0.isNumber }).first.flatMap { Int($0) }
    }

    /// True when `reps` describes a duration ("30 sec", "45s", "1 min").
    var isTimed: Bool {
        let lower = reps.lowercased()
        if lower.contains("rep") { return false }
        return lower.contains("sec") || lower.contains("min")
            || lower.range(of: #"^\s*\d+\s*s\s*$"#, options: .regularExpression) != nil
    }

    /// Length of one working set in seconds.
    /// Timed sets use their stated length; rep-based sets are estimated at ~3 s per rep.
    var workSeconds: Int {
        let lower = reps.lowercased()
        guard let n = firstNumber, n > 0 else { return 40 }
        if lower.contains("min") && !lower.contains("rep") { return min(n * 60, 600) }
        if isTimed { return min(n, 600) }
        return min(max(n * 3, 20), 90)
    }

    /// Human label for the target: "12 reps" or "30 sec".
    var targetLabel: String {
        if isTimed || reps.lowercased().contains("rep") { return reps }
        return "\(reps) reps"
    }

    var isBodyweight: Bool {
        let e = equipment.lowercased()
        return e == "none" || e.isEmpty || e.contains("bodyweight")
    }
}

struct WorkoutPlan: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var durationMinutes: Int
    var exercises: [PlanExercise]
    var coachNote: String

    var totalSets: Int { exercises.reduce(0) { $0 + $1.setCount } }

    /// Estimated run time of the automated session, in seconds.
    var estimatedSeconds: Int {
        exercises.enumerated().reduce(0) { total, item in
            let (i, e) = item
            let rests = i == exercises.count - 1 ? e.setCount - 1 : e.setCount
            return total + e.workSeconds * e.setCount + e.restSeconds * rests
        }
    }
}

extension WorkoutPlan {
    init(_ workout: Workout) {
        self.init(
            id: UUID(),
            title: workout.title,
            durationMinutes: workout.durationMinutes,
            exercises: workout.exercises.map {
                PlanExercise(
                    name: $0.name,
                    instruction: $0.instructions,
                    sets: $0.sets,
                    reps: $0.reps,
                    restSeconds: $0.restSeconds,
                    equipment: $0.equipment
                )
            },
            coachNote: workout.coachNote
        )
    }

    /// Used by previews.
    static let sample = WorkoutPlan(
        id: UUID(),
        title: "Full-Body Starter",
        durationMinutes: 15,
        exercises: [
            PlanExercise(name: "Jumping Jacks", instruction: ["Stand tall.", "Jump your feet out while raising your arms."],
                         sets: 1, reps: "45 sec", restSeconds: 0, equipment: "None"),
            PlanExercise(name: "Goblet Squat", instruction: ["Hold the dumbbell at your chest.", "Sit back until your thighs are parallel to the floor."],
                         sets: 3, reps: "12", restSeconds: 45, equipment: "Dumbbell"),
            PlanExercise(name: "Push-Ups", instruction: ["Keep your body in a straight line.", "Lower your chest, then press up."],
                         sets: 3, reps: "10", restSeconds: 45, equipment: "None")
        ],
        coachNote: "Keep a steady pace and focus on form."
    )
}
