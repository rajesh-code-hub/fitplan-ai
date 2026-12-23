//
//  LogsViewModel.swift
//  FitPlanAI
//

import Foundation
import Observation

struct LogMonthGroup: Identifiable {
    let month: Date
    let sessions: [SessionLog]
    var id: Date { month }
}

@MainActor
@Observable
final class LogsViewModel {
    enum Filter: String, CaseIterable, Identifiable {
        case all = "All"
        case completed = "Completed"
        case endedEarly = "Ended early"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .all: "square.stack.fill"
            case .completed: "checkmark.circle.fill"
            case .endedEarly: "flag.fill"
            }
        }
    }

    private let repository: SessionRepository
    var filter: Filter = .all

    init(dependencies: AppDependencies) {
        repository = dependencies.repository
    }

    var sessions: [SessionLog] { repository.sessions }

    var filteredSessions: [SessionLog] {
        switch filter {
        case .all: sessions
        case .completed: sessions.filter { $0.status == .completed }
        case .endedEarly: sessions.filter { $0.status == .endedEarly }
        }
    }

    /// Newest month first, newest session first within each month.
    var groups: [LogMonthGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredSessions) { session in
            calendar.dateInterval(of: .month, for: session.startedAt)?.start ?? session.startedAt
        }
        return grouped
            .map { LogMonthGroup(month: $0.key, sessions: $0.value.sorted { $0.startedAt > $1.startedAt }) }
            .sorted { $0.month > $1.month }
    }

    var subtitle: String {
        let stats = WorkoutStats(sessions: sessions)
        return "\(stats.totalWorkouts) sessions · \(Format.duration(stats.totalActiveSeconds)) total"
    }

    var emptyTitle: String { sessions.isEmpty ? "No sessions yet" : "Nothing here" }
    var emptyMessage: String {
        sessions.isEmpty
            ? "Every workout you finish or end early is saved here automatically."
            : "No sessions match this filter."
    }

    func delete(_ session: SessionLog) {
        repository.delete(session)
    }
}
