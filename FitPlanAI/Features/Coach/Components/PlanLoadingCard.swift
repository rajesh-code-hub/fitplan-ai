//
//  PlanLoadingCard.swift
//  FitPlanAI
//

import SwiftUI

struct PlanLoadingCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.aiGradient)
                    .symbolEffect(.pulse, options: .repeating)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Coach is building your plan")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    Text("Reviewing your recent workouts…")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            SkeletonBlock(height: 22, width: 220)
            HStack(spacing: 10) {
                ForEach(0..<3, id: \.self) { _ in SkeletonBlock(height: 64) }
            }
            ForEach(0..<4, id: \.self) { _ in
                HStack(spacing: 14) {
                    SkeletonBlock(height: 34, width: 34)
                    VStack(alignment: .leading, spacing: 8) {
                        SkeletonBlock(height: 14, width: 160)
                        SkeletonBlock(height: 10, width: 220)
                    }
                }
            }
        }
        .premiumCard()
    }
}
