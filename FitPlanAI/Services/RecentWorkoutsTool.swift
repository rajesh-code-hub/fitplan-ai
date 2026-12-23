//
//  RecentWorkoutsTool.swift
//  FitPlanAI
//
//  Tool calling: the model decides when it needs the user's data,
//  calls this, and grounds its answer in the result.
//

import FoundationModels

struct RecentWorkoutsTool: Tool {
    let name = "getRecentWorkouts"
    let description = "Looks up the user's recently logged workouts so the plan avoids overworking the same muscles."

    let history: WorkoutHistory

    @Generable
    struct Arguments {
        @Guide(description: "How many days back to look", .range(1...14))
        var days: Int
    }

    func call(arguments: Arguments) async throws -> String {
        await history.summary(lastDays: arguments.days)
    }
}
