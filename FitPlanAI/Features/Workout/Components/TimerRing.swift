//
//  TimerRing.swift
//  FitPlanAI
//
//  Circular countdown used by the live session.
//

import SwiftUI

struct TimerRing: View {
    /// 0…1 progress through the current step.
    let progress: Double
    /// Seconds remaining.
    let remaining: TimeInterval
    let tint: Color
    let caption: String
    var isPaused = false
    var lineWidth: CGFloat = 18

    private var seconds: Int { Int(remaining.rounded(.up)) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.06), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(1 - progress, 0.0001))
                .stroke(
                    AngularGradient(colors: [tint.opacity(0.55), tint], center: .center),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: tint.opacity(isPaused ? 0 : 0.55), radius: 14)
                .animation(.linear(duration: 0.1), value: progress)

            VStack(spacing: 6) {
                Text(Format.clock(seconds))
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Theme.textPrimary)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy, value: seconds)
                Text(caption)
                    .font(.caption.weight(.heavy))
                    .tracking(1.4)
                    .textCase(.uppercase)
                    .foregroundStyle(isPaused ? Theme.amber : tint)
            }
        }
        .opacity(isPaused ? 0.6 : 1)
        .animation(.easeInOut(duration: 0.25), value: isPaused)
    }
}

#Preview {
    TimerRing(progress: 0.35, remaining: 26, tint: Theme.accent, caption: "Work")
        .frame(width: 260, height: 260)
        .padding()
        .background(Theme.background)
}
