//
//  WorkoutView.swift
//  FitPlanAI
//
//  A single workout. Switches between plan setup, the live
//  hands-free session, and the completion summary.
//

import SwiftUI

struct WorkoutView: View {
    @State private var viewModel: WorkoutViewModel

    init(viewModel: WorkoutViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.status {
            case .idle:
                PlanSetupView(viewModel: viewModel)
            case .running, .paused:
                ActiveSessionView(viewModel: viewModel)
            case .finished(let log):
                SessionSummaryView(
                    log: log,
                    onDone: viewModel.finishSummary,
                    onViewLogs: viewModel.viewLogs
                )
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.88), value: viewModel.status)
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    WorkoutView(viewModel: WorkoutViewModel(dependencies: .preview(), plan: .sample))
        .preferredColorScheme(.dark)
}
