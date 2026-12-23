//
//  AppRouter.swift
//  FitPlanAI
//
//  Single source of truth for navigation, so any ViewModel can navigate
//  without knowing about the views.
//

import Observation

enum AppTab: Hashable {
    case dashboard, coach, workout, logs
}

enum AppRoute: Hashable {
    case workout(WorkoutPlan)
}

@MainActor
@Observable
final class AppRouter {
    var selectedTab: AppTab = .dashboard
    var path: [AppRoute] = []

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    /// Pushed screens cover the tab bar, so they must be dismissed for the tab to be visible.
    func show(_ tab: AppTab) {
        path.removeAll()
        selectedTab = tab
    }
}
