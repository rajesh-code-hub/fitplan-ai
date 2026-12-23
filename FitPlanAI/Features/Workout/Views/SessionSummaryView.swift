//
//  SessionSummaryView.swift
//  FitPlanAI
//
//  Shown after a session completes or is ended early. The log is already saved.
//

import SwiftUI

struct SessionSummaryView: View {
    let log: SessionLog
    let onDone: () -> Void
    let onViewLogs: () -> Void

    @State private var appeared = false

    private var tint: Color { log.isCompleted ? Theme.accent : Theme.amber }

    var body: some View {
        ScreenContainer(spacing: 22) {

            ScrollView {
                VStack(spacing: 22) {
                    hero

                    HStack(spacing: 12) {
                        StatTile(icon: "stopwatch.fill", value: Format.duration(log.durationSeconds), unit: "",
                                 label: "Duration", tint: Theme.accent)
                        StatTile(icon: "repeat", value: "\(log.setsCompleted)/\(log.totalSets)", unit: "",
                                 label: "Sets", tint: Theme.sky)
                        StatTile(icon: "figure.strengthtraining.traditional",
                                 value: "\(log.exercisesCompleted.count)/\(log.totalExercises)", unit: "",
                                 label: "Exercises", tint: Theme.violet)
                    }

                    if !log.exercisesCompleted.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Completed")
                                .font(.headline)
                                .foregroundStyle(Theme.textPrimary)
                            ForEach(log.exercisesCompleted, id: \.self) { name in
                                Label(name, systemImage: "checkmark.circle.fill")
                                    .font(.subheadline)
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(Theme.accent, Theme.textPrimary)
                            }
                        }
                        .premiumCard()
                    }

                    VStack(spacing: 12) {
                        Button("Done", systemImage: "checkmark", action: onDone)
                            .buttonStyle(GlowButtonStyle())
                        Button("View in Logs", systemImage: "list.bullet.rectangle.portrait", action: onViewLogs)
                            .buttonStyle(SubtleButtonStyle())
                    }
                    .padding(.top, 4)
                }.padding(.horizontal, 20)
            }.scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)
        }
        .onAppear { appeared = true }
        .sensoryFeedback(.success, trigger: appeared)
    }

    private var hero: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.15))
                    .frame(width: 120, height: 120)
                Circle()
                    .strokeBorder(tint.opacity(0.4), lineWidth: 1)
                    .frame(width: 120, height: 120)
                Image(systemName: log.isCompleted ? "trophy.fill" : "flag.checkered")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(tint)
                    .symbolEffect(.bounce, value: appeared)
            }
            .shadow(color: tint.opacity(0.4), radius: 30)
            .scaleEffect(appeared ? 1 : 0.6)
            .opacity(appeared ? 1 : 0)
            .animation(.spring(response: 0.6, dampingFraction: 0.6), value: appeared)

            VStack(spacing: 6) {
                Text(log.isCompleted ? "Workout complete!" : "Workout ended")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Text(log.title)
                    .font(.headline)
                    .foregroundStyle(Theme.textSecondary)
            }

            Badge(text: "Saved to Logs", icon: "tray.full.fill", tint: tint)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 24)
    }
}
