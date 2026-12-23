//
//  PlanSetupView.swift
//  FitPlanAI
//
//  Initial state of the Workout tab: plan preview + Start Exercise.
//

import SwiftUI

struct PlanSetupView: View {
    let viewModel: WorkoutViewModel

    var body: some View {
        ScreenContainer {
            ScrollView {
                VStack {
                    ScreenHeader(
                        eyebrow: "Start Exercise",
                        title: "Ready when you are",
                        subtitle: "Tap once. The timer runs every set and rest for you.",
                        onBack: viewModel.back
                    )
                    VStack {
                        WorkoutCard(plan: viewModel.plan)
                            .id(viewModel.plan)

                        coachPrompt
                    }.padding(.horizontal, 20)
                }

            }.scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaInset(edge: .bottom) { startBar }
    }

    private var coachPrompt: some View {
        Button(action: viewModel.openCoach) {
            HStack(spacing: 14) {
                Image(systemName: "sparkles")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Theme.aiGradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Want something different?")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    Text("Build a new plan with AI Coach")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.textTertiary)
            }
            .premiumCard(padding: 16, tint: Theme.violet)
        }
        .buttonStyle(.plain)
    }

    private var startBar: some View {
        VStack(spacing: 8) {
            Button(action: viewModel.startWorkout) {
                Label("Start Exercise", systemImage: "play.fill")
            }
            .buttonStyle(GlowButtonStyle())
            .disabled(!viewModel.canStart)
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 8)
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Theme.background.opacity(0), Theme.background.opacity(0.92), Theme.background],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}
