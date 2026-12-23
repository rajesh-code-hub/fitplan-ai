//
//  SessionRepository.swift
//  FitPlanAI
//
//  SwiftData access for saved sessions. ViewModels read `sessions`
//  (observable), so a save from the Workout tab updates Dashboard and
//  Logs immediately.
//

import Foundation
import Observation
import SwiftData
import os

@MainActor
@Observable
final class SessionRepository {
    /// Newest first.
    private(set) var sessions: [SessionLog] = []

    private let logger = Logger(subsystem: "FitPlanAI", category: "SessionRepository")
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    init(container: ModelContainer) {
        self.container = container
        refresh()
    }

    // MARK: Queries

    func refresh() {
        let descriptor = FetchDescriptor<SessionLog>(
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        do {
            sessions = try context.fetch(descriptor)
        } catch {
            logger.error("Fetch failed: \(error.localizedDescription)")
            sessions = []
        }
    }

    // MARK: Mutations

    func add(_ session: SessionLog) {
        context.insert(session)
        persist()
    }

    func delete(_ session: SessionLog) {
        context.delete(session)
        persist()
    }

    private func persist() {
        do {
            try context.save()
        } catch {
            logger.error("Save failed: \(error.localizedDescription)")
        }
        refresh()
    }
}

// MARK: - Sample data

extension SessionRepository {
    /// Fills an in-memory store for previews.
    func addSampleSessions() {
        let now = Date.now
        let samples: [(Int, String, Int, SessionStatus)] = [
            (0, "Full-Body Starter", 14, .completed),
            (1, "Leg Day Burner", 32, .completed),
            (2, "Upper Body Pump", 18, .endedEarly),
            (4, "Core Crusher", 22, .completed),
            (9, "Mobility Flow", 15, .completed)
        ]
        for (daysAgo, title, minutes, status) in samples {
            let start = Calendar.current.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            add(SessionLog(
                startedAt: start,
                endedAt: start.addingTimeInterval(TimeInterval(minutes * 60)),
                title: title,
                durationSeconds: minutes * 60,
                setsCompleted: status == .completed ? 14 : 8,
                totalSets: 14,
                exercisesCompleted: ["Jumping Jacks", "Bodyweight Squats", "Push-Ups"],
                totalExercises: 6,
                status: status
            ))
        }
    }
}
