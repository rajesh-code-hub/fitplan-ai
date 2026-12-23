//
//  WorkoutListView.swift
//  FitPlanAI
//

import SwiftUI

struct WorkoutListView: View {
    let viewModel: WorkoutListViewModel

    var body: some View {
        ScreenContainer {
            VStack(alignment: .leading) {
                ScreenHeader(
                    eyebrow: "Workouts",
                    title: "Select your workout",
                    subtitle: "Choose a saved plan to get started"
                )
                if viewModel.plans.isEmpty {
                    EmptyStateCard(
                        icon: "list.bullet.rectangle.portrait.fill",
                        title: "No workouts yet",
                        message: "Head over to the AI Coach tab to generate a personalized routine tailored to your goals and equipment."
                    )
                } else {
                    planList
                }
            }
            .padding(.horizontal, 20)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private var planList: some View {
        List(viewModel.plans) { plan in
            Button {
                viewModel.open(plan)
            } label: {
                WorkoutRow(workout: plan)
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
            .swipeActions {
                Button(role: .destructive) {
                    viewModel.delete(plan)
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .tint(.red)
            }
        }
        .listStyle(.plain)
        .listRowSpacing(10)
    }
}

#Preview {
    WorkoutListView(viewModel: WorkoutListViewModel(dependencies: .preview()))
        .preferredColorScheme(.dark)
}
