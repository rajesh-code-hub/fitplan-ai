//
//  WorkoutStats.swift
//  FitPlanAI
//
//  Pure, testable metrics derived from saved sessions.
//

import Foundation

struct DayMinutes: Identifiable {
    let date: Date
    let minutes: Int
    var id: Date { date }
}

struct WorkoutStats {
    let sessions: [SessionLog]
    var calendar: Calendar = .current
    var now: Date = .now

    var totalWorkouts: Int { sessions.count }
    var completedWorkouts: Int { sessions.filter(\.isCompleted).count }
    var totalActiveSeconds: Int { sessions.reduce(0) { $0 + $1.durationSeconds } }

    var completionRate: Double {
        guard !sessions.isEmpty else { return 0 }
        return Double(completedWorkouts) / Double(sessions.count)
    }

    /// Days ago (0 = today) for a date.
    func daysAgo(_ date: Date) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0
    }

    /// Consecutive days with a session, counting back from today
    /// (or from yesterday if nothing is logged yet today).
    var currentStreak: Int {
        let offsets = Set(sessions.map { daysAgo($0.startedAt) })
        var day = offsets.contains(0) ? 0 : 1
        var streak = 0
        while offsets.contains(day) {
            streak += 1
            day += 1
        }
        return streak
    }

    func activeDayOffsets(lastDays days: Int = 7) -> Set<Int> {
        Set(sessions.map { daysAgo($0.startedAt) }.filter { $0 < days })
    }

    /// Active minutes per day for the last `days` days, oldest first.
    func minutesByDay(lastDays days: Int = 7) -> [DayMinutes] {
        let today = calendar.startOfDay(for: now)
        return (0..<days).reversed().compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let seconds = sessions
                .filter { calendar.isDate($0.startedAt, inSameDayAs: date) }
                .reduce(0) { $0 + $1.durationSeconds }
            return DayMinutes(date: date, minutes: Int((Double(seconds) / 60).rounded()))
        }
    }

    private var weekSessionsList: [SessionLog] { sessions.filter { daysAgo($0.startedAt) < 7 } }
    var weekSessions: Int { weekSessionsList.count }
    var weekActiveSeconds: Int { weekSessionsList.reduce(0) { $0 + $1.durationSeconds } }

    /// History in the shape the AI tool expects.
    var history: WorkoutHistory {
        WorkoutHistory(entries: sessions.map {
            LoggedWorkout(daysAgo: daysAgo($0.startedAt), focus: $0.title, minutes: $0.minutes)
        })
    }
}
