//
//  CoachView.swift
//  FitPlanAI
//
//  AI Coach tab: describe a workout, get a plan, send it to the Workout tab.
//

import SwiftUI

struct CoachView: View {
    @Bindable var viewModel: CoachViewModel

    var body: some View {
        ScreenContainer {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    ScreenHeader(
                        eyebrow: "AI Coach",
                        title: "Plan your session",
                        subtitle: "Describe what you want. The coach checks your recent sessions first."
                    )

                    PlanComposer(viewModel: viewModel)

                    if viewModel.isGenerating {
                        PlanLoadingCard()
                            .transition(.opacity)
                    } else if let plan = viewModel.workoutPlan {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(title: "Current plan", trailing: "From AI Coach")
                            WorkoutCard(plan: plan)
                                .id(plan)
                            Button(action: viewModel.usePlan) {
                                Label("Use this plan", systemImage: "arrow.right")
                            }
                            .buttonStyle(GlowButtonStyle())
                            .padding(.top, 4)
                            .padding(.bottom, 20)
                        }
                        .transition(.opacity)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.86), value: viewModel.isGenerating)
        .sensoryFeedback(trigger: viewModel.phase) { _, phase in
            switch phase {
            case .ready: return .success
            case .failed: return .error
            case .idle, .loading: return nil
            }
        }
    }
}

#Preview {
    CoachView(viewModel: CoachViewModel(dependencies: .preview()))
        .preferredColorScheme(.dark)
}
