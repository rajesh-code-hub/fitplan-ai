//
//  SessionComponents.swift
//  FitPlanAI
//
//  Building blocks of the live session screen.
//

import SwiftUI

struct SessionTopBar: View {
    let title: String
    let setsCompleted: Int
    let totalSets: Int
    let progress: Double
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                BackButton(action: onBack)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Text("\(setsCompleted) of \(totalSets) sets done")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }

            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(Theme.accentGradient)
                        .frame(width: max(geo.size.width * progress, progress > 0 ? 8 : 0))
                        .animation(.spring(response: 0.5), value: progress)
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 6)
        }
    }
}

struct ExerciseHeadline: View {
    let overline: String
    let name: String
    let detail: String
    let exercise: PlanExercise

    var body: some View {
        VStack(spacing: 10) {
            Text(overline)
                .font(.caption.weight(.heavy))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Theme.textTertiary)
            Text(name)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if !exercise.instruction.isEmpty {
                Text(exercise.instruction.joined(separator: "\n"))
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 6) {
                InfoTag(icon: exercise.isTimed ? "timer" : "repeat", text: detail, tint: Theme.accent)
                InfoTag(icon: exercise.isBodyweight ? "figure.walk" : "dumbbell.fill",
                        text: exercise.isBodyweight ? "Bodyweight" : exercise.equipment)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct UpNextCard: View {
    let exercise: PlanExercise
    let set: Int
    var highlighted = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "forward.end.fill")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(highlighted ? Theme.sky : Theme.textSecondary)
                .frame(width: 40, height: 40)
                .background((highlighted ? Theme.sky : .white).opacity(0.12),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text("Up next")
                    .font(.caption2.weight(.heavy))
                    .tracking(1)
                    .textCase(.uppercase)
                    .foregroundStyle(Theme.textTertiary)
                Text(exercise.name)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Text("Set \(set) of \(exercise.setCount) · \(exercise.targetLabel)")
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .premiumCard(padding: 14, tint: highlighted ? Theme.sky : nil)
    }
}

struct SessionControls: View {
    let isPaused: Bool
    let onToggle: () -> Void
    let onEnd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onEnd) {
                Label("End", systemImage: "stop.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Theme.coral)
                    .frame(width: 110, height: 58)
                    .background(Capsule().fill(Theme.coral.opacity(0.14)))
                    .overlay(Capsule().strokeBorder(Theme.coral.opacity(0.35)))
            }
            .buttonStyle(.plain)

            Button(action: onToggle) {
                Label(isPaused ? "Resume" : "Pause", systemImage: isPaused ? "play.fill" : "pause.fill")
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(GlowButtonStyle())
        }
    }
}
