import Foundation
import Testing
@testable import FitPlanAI

@MainActor
struct WorkoutLogicTests {
    private func exercise(reps: String) -> PlanExercise {
        PlanExercise(name: "", instruction: [], sets: 1, reps: reps, restSeconds: 0, equipment: "None")
    }

    private func session(daysAgo: Int, status: SessionStatus = .completed) -> SessionLog {
        let start = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        return SessionLog(
            startedAt: start, endedAt: start, title: "Legs", durationSeconds: 600,
            setsCompleted: 1, totalSets: 1, exercisesCompleted: [], totalExercises: 1, status: status
        )
    }

    @Test(arguments: [("30 sec", 30), ("45s", 45), ("1 min", 60), ("12", 36), ("12 reps", 36), ("max", 40)])
    func workSecondsAreParsedFromTheModelsText(reps: String, seconds: Int) {
        #expect(exercise(reps: reps).workSeconds == seconds)
    }

    @Test func streakStopsAtTheFirstMissedDay() {
        let stats = WorkoutStats(sessions: [session(daysAgo: 0), session(daysAgo: 1), session(daysAgo: 3)])
        #expect(stats.currentStreak == 2)
    }

    @Test func completionRateCountsSessionsEndedEarly() {
        let stats = WorkoutStats(sessions: [session(daysAgo: 0), session(daysAgo: 1, status: .endedEarly)])
        #expect(stats.completionRate == 0.5)
    }

    @Test func historySummaryOnlyIncludesTheRequestedDays() {
        let stats = WorkoutStats(sessions: [session(daysAgo: 1), session(daysAgo: 9)])
        #expect(stats.history.summary(lastDays: 7) == "1 days ago: Legs, 10 min")
    }

    @Test func showingATabDismissesPushedScreens() {
        let router = AppRouter()
        router.push(.workout(.sample))
        router.show(.coach)
        #expect(router.path.isEmpty)
        #expect(router.selectedTab == .coach)
    }
}
