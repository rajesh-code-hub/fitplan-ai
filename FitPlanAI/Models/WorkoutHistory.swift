//
//  WorkoutHistory.swift
//  FitPlanAI
//
//  A compact view of past sessions, in the shape the AI tool needs.
//

struct LoggedWorkout {
    let daysAgo: Int
    let focus: String
    let minutes: Int
}

struct WorkoutHistory {
    let entries: [LoggedWorkout]

    func summary(lastDays: Int) -> String {
        let recent = entries.filter { $0.daysAgo <= lastDays }
        guard !recent.isEmpty else { return "No workouts logged in the last \(lastDays) days." }
        return recent
            .map { "\($0.daysAgo) days ago: \($0.focus), \($0.minutes) min" }
            .joined(separator: "\n")
    }
}
