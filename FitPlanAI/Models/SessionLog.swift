//
//  SessionLog.swift
//  FitPlanAI
//
//  One saved workout session (completed or ended early), persisted with SwiftData.
//

import Foundation
import SwiftData

enum SessionStatus: String, Codable, CaseIterable {
    case completed
    case endedEarly
}

@Model
final class SessionLog {
    @Attribute(.unique) var id: UUID
    var startedAt: Date
    var endedAt: Date
    var title: String
    var durationSeconds: Int
    var setsCompleted: Int
    var totalSets: Int
    /// Names of exercises where every set was finished.
    var exercisesCompleted: [String]
    var totalExercises: Int
    /// Stored as a raw string so it stays easy to query and migrate.
    var statusRaw: String

    init(
        id: UUID = UUID(),
        startedAt: Date,
        endedAt: Date,
        title: String,
        durationSeconds: Int,
        setsCompleted: Int,
        totalSets: Int,
        exercisesCompleted: [String],
        totalExercises: Int,
        status: SessionStatus
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.title = title
        self.durationSeconds = durationSeconds
        self.setsCompleted = setsCompleted
        self.totalSets = totalSets
        self.exercisesCompleted = exercisesCompleted
        self.totalExercises = totalExercises
        self.statusRaw = status.rawValue
    }

    var status: SessionStatus { SessionStatus(rawValue: statusRaw) ?? .completed }
    var isCompleted: Bool { status == .completed }
    var minutes: Int { Int((Double(durationSeconds) / 60).rounded()) }
}
