//
//  DashboardViewModel.swift
//  FitPlanAI
//

import Foundation
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    private let repository: SessionRepository
    private let router: AppRouter

    init(dependencies: AppDependencies) {
        repository = dependencies.repository
        router = dependencies.router
    }

    /// Recomputed whenever the repository's sessions change.
    var stats: WorkoutStats { WorkoutStats(sessions: repository.sessions) }

    // MARK: Header

    var greeting: String {
        switch Calendar.current.component(.hour, from: .now) {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        default: "Good evening"
        }
    }

    var subtitle: String {
        repository.sessions.isEmpty ? "Let's log your first session." : "Here's how you're moving."
    }

    // MARK: Stat tiles

    var totalWorkoutsText: String { "\(stats.totalWorkouts)" }

    var activeTime: (value: String, unit: String) {
        let minutes = stats.totalActiveSeconds / 60
        return minutes >= 60
            ? (String(format: "%.1f", Double(minutes) / 60), "hrs")
            : ("\(minutes)", "min")
    }

    var streakText: String { "\(stats.currentStreak)" }
    var streakUnit: String { stats.currentStreak == 1 ? "day" : "days" }
    var completionText: String { "\(Int((stats.completionRate * 100).rounded()))" }

    // MARK: Weekly card
    var weekSummary: String {
        "\(stats.weekSessions) sessions · \(Format.duration(stats.weekActiveSeconds)) active"
    }
    var minutesByDay: [DayMinutes] { stats.minutesByDay() }
    var chartPeak: Int { max(minutesByDay.map(\.minutes).max() ?? 0, 10) }
    var activeDayOffsets: Set<Int> { stats.activeDayOffsets() }

    // MARK: Recent
    var hasSessions: Bool { !repository.sessions.isEmpty }
    var recentSessions: [SessionLog] { Array(repository.sessions.prefix(3)) }

    // MARK: Navigation

    func showLogs() { router.selectedTab = .logs }
    func showWorkout() { router.selectedTab = .workout }
}
