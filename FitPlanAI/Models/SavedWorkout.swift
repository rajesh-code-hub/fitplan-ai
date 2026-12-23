//
//  SavedWorkout.swift
//  FitPlanAI
//
//  SwiftData record for a plan the user chose to keep.
//

import Foundation
import SwiftData

@Model
final class SavedWorkout {
    @Attribute(.unique) var id: UUID
    var title: String
    var durationMinutes: Int
    var exercises: [PlanExercise]
    var coachNote: String

    init(workoutPlan: WorkoutPlan) {
        id = workoutPlan.id
        title = workoutPlan.title
        durationMinutes = workoutPlan.durationMinutes
        exercises = workoutPlan.exercises
        coachNote = workoutPlan.coachNote
    }

    func toWorkoutPlan() -> WorkoutPlan {
        WorkoutPlan(
            id: id,
            title: title,
            durationMinutes: durationMinutes,
            exercises: exercises,
            coachNote: coachNote
        )
    }
}
