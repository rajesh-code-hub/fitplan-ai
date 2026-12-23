//
//  WeeklyActivityCard.swift
//  FitPlanAI
//

import SwiftUI
import Charts

struct WeeklyActivityCard: View {
    let summary: String
    let days: [DayMinutes]
    let peak: Int
    let activeOffsets: Set<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("This week")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.textPrimary)
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
            }

            Chart(days) { day in
                BarMark(
                    x: .value("Day", day.date, unit: .day),
                    y: .value("Minutes", day.minutes)
                )
                .foregroundStyle(Theme.accentGradient)
                .cornerRadius(6)
            }
            .chartYScale(domain: 0...peak)
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            .frame(height: 130)

            Rectangle().fill(Theme.stroke).frame(height: 1)

            ActivityStrip(activeOffsets: activeOffsets)
        }
        .premiumCard()
    }
}
