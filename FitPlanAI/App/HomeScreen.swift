//
//  HomeScreen.swift
//  FitPlanAI
//

import SwiftUI

/// Root: bottom tab bar. Owns one ViewModel per tab, created once.
struct HomeScreen: View {
    @Bindable private var router: AppRouter

    @State private var dashboardViewModel: DashboardViewModel
    @State private var coachViewModel: CoachViewModel
    @State private var workoutListViewModel: WorkoutListViewModel
    @State private var logsViewModel: LogsViewModel
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _router = Bindable(dependencies.router)
        _dashboardViewModel = State(initialValue: DashboardViewModel(dependencies: dependencies))
        _coachViewModel = State(initialValue: CoachViewModel(dependencies: dependencies))
        _workoutListViewModel = State(initialValue: WorkoutListViewModel(dependencies: dependencies))
        _logsViewModel = State(initialValue: LogsViewModel(dependencies: dependencies))
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            TabView(selection: $router.selectedTab) {
                Tab("Dashboard", systemImage: "square.grid.2x2.fill", value: AppTab.dashboard) {
                    DashboardView(viewModel: dashboardViewModel)
                }
                Tab("AI Coach", systemImage: "sparkles", value: AppTab.coach) {
                    CoachView(viewModel: coachViewModel)
                }
                Tab("Workout", systemImage: "figure.run", value: AppTab.workout) {
                    WorkoutListView(viewModel: workoutListViewModel)
                }
                Tab("Logs", systemImage: "list.bullet.rectangle.portrait.fill", value: AppTab.logs) {
                    LogsView(viewModel: logsViewModel)
                }
            }
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .workout(let plan):
                    WorkoutView(viewModel: WorkoutViewModel(dependencies: dependencies, plan: plan))
                }
            }
        }
        .fontDesign(.rounded)
        .task { coachViewModel.checkAvailability() }
    }
}

#Preview {
    HomeScreen(dependencies: .preview())
        .preferredColorScheme(.dark)
        .tint(Theme.accent)
}
