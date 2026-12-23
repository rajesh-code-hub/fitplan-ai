//
//  ActiveSessionView.swift
//  FitPlanAI
//
//  Live, hands-free session: countdown, current exercise or rest,
//  what's next, and Pause/Resume + End controls.
//

import SwiftUI
#if os(iOS)
import UIKit
#endif

struct ActiveSessionView: View {
    @Bindable var viewModel: WorkoutViewModel

    private var tint: Color { viewModel.phaseKind.tint }

    var body: some View {
        ZStack {
            AmbientBackground()
            RadialGradient(
                colors: [tint.opacity(viewModel.isPaused ? 0.06 : 0.22), .clear],
                center: .center, startRadius: 0, endRadius: 460
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.6), value: viewModel.phaseKind)

            GeometryReader { geo in
                let ringSize = max(min(geo.size.width - 80, 280), 180)

                ScrollView {
                    VStack(spacing: 24) {
                        SessionTopBar(
                            title: viewModel.planTitle,
                            setsCompleted: viewModel.setsCompleted,
                            totalSets: viewModel.totalSets,
                            progress: viewModel.overallProgress,
                            onBack: viewModel.requestEnd
                        )
                        .padding(.horizontal, 10)

                        Group {

                            Spacer(minLength: 0)

                            TimerRing(
                                progress: viewModel.stepProgress,
                                remaining: viewModel.remaining,
                                tint: tint,
                                caption: viewModel.phaseCaption,
                                isPaused: viewModel.isPaused
                            )
                            .frame(width: ringSize, height: ringSize)

                            phaseDetail
                                .id(viewModel.stepIndex)
                                .transition(.opacity.combined(with: .offset(y: 12)))

                            Spacer(minLength: 0)

                            SessionControls(
                                isPaused: viewModel.isPaused,
                                onToggle: viewModel.togglePause,
                                onEnd: viewModel.requestEnd
                            )
                        }.padding(.horizontal, 20)
                    }

                    .padding(.bottom, 12)
                    .frame(maxWidth: 640)
                    .frame(maxWidth: .infinity, minHeight: geo.size.height)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: viewModel.stepIndex)
        .sensoryFeedback(.impact(weight: .heavy), trigger: viewModel.stepIndex)
        .sensoryFeedback(.selection, trigger: viewModel.isPaused)
        .confirmationDialog("End this workout?", isPresented: $viewModel.isEndConfirmationPresented, titleVisibility: .visible) {
            Button("End & Save Progress", role: .destructive, action: viewModel.confirmEnd)
            Button("Keep Going", role: .cancel) {}
        } message: {
            Text("Your completed sets and time so far will be saved to Logs.")
        }
        .onChange(of: viewModel.isEndConfirmationPresented) { _, isShowing in
            if !isShowing { viewModel.endDialogDismissed() }
        }
        .onAppear { setIdleTimer(disabled: true) }
        .onDisappear { setIdleTimer(disabled: false) }
    }

    // MARK: Phase detail

    @ViewBuilder
    private var phaseDetail: some View {
        switch viewModel.currentPhase {
        case .getReady:
            if let first = viewModel.exercise(at: 0) {
                ExerciseHeadline(
                    overline: "First up",
                    name: first.name,
                    detail: "Set 1 of \(first.setCount) · \(first.targetLabel)",
                    exercise: first
                )
            }
        case let .work(index, set):
            if let exercise = viewModel.exercise(at: index) {
                ExerciseHeadline(
                    overline: "Exercise \(index + 1) of \(viewModel.exerciseCount)",
                    name: exercise.name,
                    detail: "Set \(set) of \(exercise.setCount) · \(exercise.targetLabel)",
                    exercise: exercise
                )
            }
        case let .rest(nextIndex, nextSet):
            VStack(spacing: 16) {
                VStack(spacing: 4) {
                    Text("Breathe & recover")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Next set starts automatically")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
                if let next = viewModel.exercise(at: nextIndex) {
                    UpNextCard(exercise: next, set: nextSet, highlighted: true)
                }
            }
        case nil:
            EmptyView()
        }
    }

    /// Keep the screen awake during a hands-free session.
    private func setIdleTimer(disabled: Bool) {
        #if os(iOS)
        UIApplication.shared.isIdleTimerDisabled = disabled
        #endif
    }
}

extension SessionPhaseKind {
    var tint: Color {
        switch self {
        case .getReady: Theme.violet
        case .work: Theme.accent
        case .rest: Theme.sky
        }
    }
}

#Preview {
    let viewModel = WorkoutViewModel(dependencies: .preview(), plan: .sample)
    viewModel.startWorkout()
    return ActiveSessionView(viewModel: viewModel)
        .preferredColorScheme(.dark)
}
