//
//  DashboardView.swift
//  FitPlanAI
//
//  Progress metrics computed live from saved sessions.
//

import SwiftUI

struct DashboardView: View {
    let viewModel: DashboardViewModel

    var body: some View {
        ScreenContainer {

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    BrandBar()

                    ScreenHeader(title: viewModel.greeting, subtitle: viewModel.subtitle)

                    statsGrid

                    WeeklyActivityCard(
                        summary: viewModel.weekSummary,
                        days: viewModel.minutesByDay,
                        peak: viewModel.chartPeak,
                        activeOffsets: viewModel.activeDayOffsets
                    )

                    recentSection
                }.padding(.horizontal, 20)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
    }

    // MARK: Stats

    private var statsGrid: some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Your progress", trailing: "All time")
            LazyVGrid(columns: columns, spacing: 12) {
                StatTile(icon: "flame.fill", value: viewModel.totalWorkoutsText, unit: "",
                         label: "Workouts", tint: Theme.coral)
                StatTile(icon: "clock.fill", value: viewModel.activeTime.value, unit: viewModel.activeTime.unit,
                         label: "Active time", tint: Theme.accent)
                StatTile(icon: "bolt.fill", value: viewModel.streakText, unit: viewModel.streakUnit,
                         label: "Current streak", tint: Theme.sky)
                StatTile(icon: "checkmark.seal.fill", value: viewModel.completionText, unit: "%",
                         label: "Completion rate", tint: Theme.violet)
            }
        }
    }

    // MARK: Recent

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Recent activity")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if viewModel.hasSessions {
                    Button("See all", action: viewModel.showLogs)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .buttonStyle(.plain)
                }
            }

            if viewModel.hasSessions {
                VStack(spacing: 10) {
                    ForEach(viewModel.recentSessions) { log in
                        LogRow(log: log, compact: true)
                    }
                }
            } else {
                EmptyStateCard(
                    icon: "figure.run.circle.fill",
                    title: "No sessions yet",
                    message: "Finish or end a workout and it'll show up here with your stats."
                ) {
                    Button("Start a workout", systemImage: "play.fill", action: viewModel.showWorkout)
                        .buttonStyle(SubtleButtonStyle())
                        .padding(.top, 4)
                }
            }
        }
    }
}

#Preview {
    DashboardView(viewModel: DashboardViewModel(dependencies: .preview()))
        .preferredColorScheme(.dark)
}
