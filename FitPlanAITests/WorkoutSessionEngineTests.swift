import Foundation
import Testing
@testable import FitPlanAI

@MainActor
struct WorkoutSessionEngineTests {
    /// A clock the test moves by hand.
    private final class TestClock {
        var date = Date(timeIntervalSinceReferenceDate: 0)
        func advance(_ seconds: TimeInterval) { date += seconds }
    }

    private let plan = WorkoutPlan(
        id: UUID(),
        title: "Test",
        durationMinutes: 10,
        exercises: [
            PlanExercise(name: "Plank", instruction: [], sets: 2, reps: "30 sec", restSeconds: 10, equipment: "None"),
            PlanExercise(name: "Squat", instruction: [], sets: 1, reps: "12", restSeconds: 20, equipment: "None")
        ],
        coachNote: ""
    )

    private func finishedLog(_ engine: WorkoutSessionEngine) -> SessionLog? {
        if case .finished(let log) = engine.status { return log }
        return nil
    }

    @Test func stepsEndWithTheLastSetAndNoTrailingRest() {
        let steps = WorkoutSessionEngine.buildSteps(for: plan)
        #expect(steps.map(\.duration) == [5, 30, 10, 30, 10, 36])
        #expect(steps.last?.phase == .work(exerciseIndex: 1, set: 1))
    }

    @Test func timeInBackgroundAfterTheLastSetIsNotCounted() {
        let clock = TestClock()
        let engine = WorkoutSessionEngine(currentDate: { clock.date })
        engine.start(plan: plan)

        clock.advance(3600)
        engine.tick()

        let log = finishedLog(engine)
        #expect(log?.status == .completed)
        #expect(log?.durationSeconds == 121)
        #expect(log?.setsCompleted == 3)
        #expect(log?.exercisesCompleted == ["Plank", "Squat"])
    }

    @Test func pausedTimeIsNotCounted() {
        let clock = TestClock()
        let engine = WorkoutSessionEngine(currentDate: { clock.date })
        engine.start(plan: plan)

        clock.advance(10)
        engine.tick()
        engine.pause()
        clock.advance(100)
        engine.resume()
        clock.advance(5)
        engine.end()

        let log = finishedLog(engine)
        #expect(log?.status == .endedEarly)
        #expect(log?.durationSeconds == 15)
        #expect(log?.setsCompleted == 0)
    }
}
