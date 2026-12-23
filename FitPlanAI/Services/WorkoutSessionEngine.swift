//
//  WorkoutSessionEngine.swift
//  FitPlanAI
//
//  Hands-free workout timer. After `start(plan:)` it runs
//  Get Ready → Set → Rest → Set → … → Finished with no further input.
//  Timing is based on wall-clock end dates, so pause/resume and
//  backgrounding stay accurate.
//

import Foundation
import Observation

@MainActor
@Observable
final class WorkoutSessionEngine {

    enum Phase: Equatable {
        case getReady
        case work(exerciseIndex: Int, set: Int)
        case rest(nextExerciseIndex: Int, nextSet: Int)
    }

    struct Step: Equatable {
        let phase: Phase
        let duration: TimeInterval
    }

    enum Status: Equatable {
        case idle
        case running
        case paused
        case finished(SessionLog)
    }

    static let getReadySeconds: TimeInterval = 5

    // MARK: Observable state

    private(set) var status: Status = .idle
    private(set) var plan: WorkoutPlan?
    private(set) var steps: [Step] = []
    private(set) var stepIndex = 0
    /// Seconds left in the current step.
    private(set) var remaining: TimeInterval = 0
    private(set) var setsCompleted = 0

    // MARK: Internals

    @ObservationIgnored private var completedSetsPerExercise: [Int] = []
    @ObservationIgnored private var stepEndDate: Date?
    @ObservationIgnored private var startedAt: Date?
    @ObservationIgnored private var pausedAt: Date?
    @ObservationIgnored private var pausedTotal: TimeInterval = 0
    @ObservationIgnored private var ticker: Task<Void, Never>?

    /// Injected so tests can control time.
    @ObservationIgnored private let currentDate: () -> Date

    /// Called once when a session finishes or is ended early. Used to save the log.
    @ObservationIgnored var onFinish: ((SessionLog) -> Void)?

    init(currentDate: @escaping () -> Date = { .now }) {
        self.currentDate = currentDate
    }

    // MARK: Derived

    var isActive: Bool { status == .running || status == .paused }
    var isPaused: Bool { status == .paused }

    var currentStep: Step? { steps.indices.contains(stepIndex) ? steps[stepIndex] : nil }

    /// 0…1 progress through the current step.
    var stepProgress: Double {
        guard let step = currentStep, step.duration > 0 else { return 0 }
        return min(max(1 - remaining / step.duration, 0), 1)
    }

    var totalSets: Int { plan?.totalSets ?? 0 }

    /// 0…1 progress through the whole workout, by sets.
    var overallProgress: Double {
        totalSets == 0 ? 0 : Double(setsCompleted) / Double(totalSets)
    }

    /// The next working set after the current step, if any.
    var nextWorkStep: (exercise: PlanExercise, set: Int)? {
        guard let plan else { return nil }
        for step in steps.dropFirst(stepIndex + 1) {
            if case let .work(i, s) = step.phase { return (plan.exercises[i], s) }
        }
        return nil
    }

    func exercise(at index: Int) -> PlanExercise? {
        guard let plan, plan.exercises.indices.contains(index) else { return nil }
        return plan.exercises[index]
    }

    /// Active (un-paused) seconds between the start and `date`.
    private func activeSeconds(until date: Date) -> Int {
        guard let startedAt else { return 0 }
        return max(Int((date.timeIntervalSince(startedAt) - pausedTotal).rounded()), 0)
    }

    // MARK: Controls

    func start(plan: WorkoutPlan) {
        ticker?.cancel()
        self.plan = plan
        steps = Self.buildSteps(for: plan)
        completedSetsPerExercise = Array(repeating: 0, count: plan.exercises.count)
        setsCompleted = 0
        stepIndex = 0
        pausedAt = nil
        pausedTotal = 0
        let now = currentDate()
        startedAt = now
        guard let first = steps.first else { return }
        stepEndDate = now.addingTimeInterval(first.duration)
        remaining = first.duration
        status = .running
        startTicker()
    }

    func pause() {
        guard status == .running, let end = stepEndDate else { return }
        let now = currentDate()
        pausedAt = now
        remaining = max(end.timeIntervalSince(now), 0)
        ticker?.cancel()
        status = .paused
    }

    func resume() {
        guard status == .paused, let pausedAt else { return }
        let now = currentDate()
        pausedTotal += now.timeIntervalSince(pausedAt)
        self.pausedAt = nil
        stepEndDate = now.addingTimeInterval(remaining)
        status = .running
        startTicker()
    }

    func togglePause() {
        isPaused ? resume() : pause()
    }

    /// Ends early and saves progress so far.
    func end() {
        guard isActive else { return }
        finish(as: .endedEarly, at: currentDate())
    }

    /// Back to the idle "Start Exercise" state.
    func reset() {
        ticker?.cancel()
        ticker = nil
        status = .idle
        plan = nil
        steps = []
        stepIndex = 0
        remaining = 0
        setsCompleted = 0
        completedSetsPerExercise = []
        stepEndDate = nil
        startedAt = nil
        pausedAt = nil
        pausedTotal = 0
    }

    // MARK: Timing loop

    private func startTicker() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                self?.tick()
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
    }

    /// Moves the session to the current time. Called by the ticker, and directly by tests.
    func tick() {
        guard status == .running, var end = stepEndDate else { return }
        let now = currentDate()

        // Advance through any steps that have finished (handles returning from background).
        while now >= end {
            completeCurrentStep()
            stepIndex += 1
            guard steps.indices.contains(stepIndex) else {
                // `end` is when the last set finished, which may be long before
                // `now` if the app was suspended.
                finish(as: .completed, at: end)
                return
            }
            end = end.addingTimeInterval(steps[stepIndex].duration)
        }

        stepEndDate = end
        remaining = end.timeIntervalSince(now)
    }

    private func completeCurrentStep() {
        guard let step = currentStep, case let .work(i, _) = step.phase else { return }
        completedSetsPerExercise[i] += 1
        setsCompleted += 1
    }

    private func finish(as status: SessionStatus, at endDate: Date) {
        ticker?.cancel()
        ticker = nil
        guard let plan, let startedAt else { return }

        let elapsed = activeSeconds(until: pausedAt ?? endDate)
        let finishedNames = plan.exercises.enumerated()
            .filter { completedSetsPerExercise[$0.offset] >= $0.element.setCount }
            .map(\.element.name)

        let log = SessionLog(
            startedAt: startedAt,
            endedAt: endDate,
            title: plan.title,
            durationSeconds: elapsed,
            setsCompleted: setsCompleted,
            totalSets: plan.totalSets,
            exercisesCompleted: finishedNames,
            totalExercises: plan.exercises.count,
            status: status
        )

        remaining = 0
        self.status = .finished(log)
        onFinish?(log)
    }

    // MARK: Step builder

    static func buildSteps(for plan: WorkoutPlan) -> [Step] {
        var result = [Step(phase: .getReady, duration: getReadySeconds)]
        let exercises = plan.exercises

        for (i, exercise) in exercises.enumerated() {
            let sets = exercise.setCount
            for set in 1...sets {
                result.append(Step(phase: .work(exerciseIndex: i, set: set),
                                   duration: TimeInterval(exercise.workSeconds)))

                let isLastOverall = i == exercises.count - 1 && set == sets
                guard !isLastOverall, exercise.restSeconds > 0 else { continue }

                let next = set < sets ? (i, set + 1) : (i + 1, 1)
                result.append(Step(phase: .rest(nextExerciseIndex: next.0, nextSet: next.1),
                                   duration: TimeInterval(exercise.restSeconds)))
            }
        }
        return result
    }
}
