//
//  WorkoutRow.swift
//  FitPlanAI
//

import SwiftUI

struct WorkoutRow: View {
    let workout: WorkoutPlan

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(workout.title)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
            HStack(spacing: 10) {
                metricPill(icon: "clock.fill", value: "\(max(workout.estimatedSeconds / 60, 1))", label: "est. minutes")
                metricPill(icon: "figure.strengthtraining.traditional", value: "\(workout.exercises.count)", label: "exercises")
                metricPill(icon: "flame.fill", value: "\(workout.totalSets)", label: "total sets")
            }
        }
        .premiumCard(padding: 16)
        .contentShape(Rectangle())
    }

    private func metricPill(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.accent)
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }
}
