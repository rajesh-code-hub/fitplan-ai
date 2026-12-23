//
//  LogRow.swift
//  FitPlanAI
//
//  One session in Logs (expandable) or the Dashboard (compact).
//

import SwiftUI

struct LogRow: View {
    let log: SessionLog
    var compact = false
    @State private var expanded = false

    private var tint: Color { log.isCompleted ? Theme.accent : Theme.amber }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(systemName: log.isCompleted ? "checkmark" : "flag.fill")
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(tint)
                    .frame(width: 44, height: 44)
                    .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(log.title)
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Text(log.startedAt, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute())
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 2) {
                    Text(Format.duration(log.durationSeconds))
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(Theme.textPrimary)
                    Text(compact ? (log.isCompleted ? "completed" : "ended early") : "duration")
                        .font(.caption2)
                        .foregroundStyle(compact ? tint : Theme.textTertiary)
                }
            }

            if !compact {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 6) { tags }
                    VStack(alignment: .leading, spacing: 6) { tags }
                }

                if expanded {
                    VStack(alignment: .leading, spacing: 8) {
                        Rectangle().fill(Theme.stroke).frame(height: 1)
                        if log.exercisesCompleted.isEmpty {
                            Text("No exercises fully completed.")
                                .font(.footnote)
                                .foregroundStyle(Theme.textTertiary)
                        } else {
                            ForEach(log.exercisesCompleted, id: \.self) { name in
                                Label(name, systemImage: "checkmark.circle.fill")
                                    .font(.footnote)
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(Theme.accent, Theme.textPrimary)
                            }
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
        .premiumCard(padding: 16)
        .contentShape(Rectangle())
        .onTapGesture {
            guard !compact else { return }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { expanded.toggle() }
        }
    }

    @ViewBuilder
    private var tags: some View {
        InfoTag(icon: log.isCompleted ? "checkmark.seal.fill" : "flag.fill",
                text: log.isCompleted ? "Completed" : "Ended early", tint: tint)
        InfoTag(icon: "figure.strengthtraining.traditional",
                text: "\(log.exercisesCompleted.count)/\(log.totalExercises) exercises")
        InfoTag(icon: "repeat", text: "\(log.setsCompleted)/\(log.totalSets) sets")
    }
}
