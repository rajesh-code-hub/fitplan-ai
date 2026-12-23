//
//  WorkoutCard.swift
//  FitPlanAI
//
//  Plan preview: hero header, exercise timeline and coach note.
//

import SwiftUI

struct WorkoutCard: View {
    let plan: WorkoutPlan
    @State private var appeared = false

    private var workout: WorkoutPlan { plan }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            hero
                .modifier(Reveal(appeared: appeared, index: 0))

            SectionHeader(title: "Exercises", trailing: "\(workout.exercises.count) moves")
                .padding(.top, 6)
                .modifier(Reveal(appeared: appeared, index: 1))

            VStack(spacing: 0) {
                ForEach(Array(workout.exercises.enumerated()), id: \.element.id) { index, exercise in
                    ExerciseRow(
                        index: index + 1,
                        exercise: exercise,
                        isLast: index == workout.exercises.count - 1
                    )
                    .modifier(Reveal(appeared: appeared, index: index + 2))
                }
            }
            .premiumCard(padding: 18)

            coachNote
                .modifier(Reveal(appeared: appeared, index: workout.exercises.count + 2))
        }
        .onAppear { appeared = true }
    }

    // MARK: Hero

    private var hero: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Badge(text:"AI Plan", icon: "sparkles", tint: Theme.accent)
                Spacer()
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
            }

            Text(workout.title)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                MetricPill(icon: "clock.fill", value: "\(max(workout.estimatedSeconds / 60, 1))", label: "est. minutes")
                MetricPill(icon: "figure.strengthtraining.traditional", value: "\(workout.exercises.count)", label: "exercises")
                MetricPill(icon: "flame.fill", value: "\(workout.totalSets)", label: "total sets")
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.corner + 4, style: .continuous)
                    .fill(Theme.surface)
                RoundedRectangle(cornerRadius: Theme.corner + 4, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Theme.violet.opacity(0.55), Theme.sky.opacity(0.18), .clear],
                            startPoint: .topTrailing, endPoint: .bottomLeading
                        )
                    )
                RoundedRectangle(cornerRadius: Theme.corner + 4, style: .continuous)
                    .strokeBorder(Theme.cardStroke, lineWidth: 1)
            }
        }
        .shadow(color: Theme.violet.opacity(0.25), radius: 30, y: 14)
    }

    // MARK: Coach note

    private var coachNote: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "quote.opening")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.accent)
                .frame(width: 40, height: 40)
                .background(Theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text("Coach note")
                    .font(.caption.weight(.heavy))
                    .tracking(0.8)
                    .textCase(.uppercase)
                    .foregroundStyle(Theme.textTertiary)
                Text(workout.coachNote)
                    .font(.callout)
                    .foregroundStyle(Theme.textPrimary.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .premiumCard(tint: Theme.accent)
    }

    private var shareText: String {
        var lines = ["\(workout.title) · \(workout.durationMinutes) min", ""]
        for (i, e) in workout.exercises.enumerated() {
            lines.append("\(i + 1). \(e.name) — \(e.sets) × \(e.reps), rest \(e.restSeconds)s")
        }
        lines.append("")
        lines.append(workout.coachNote)
        return lines.joined(separator: "\n")
    }
}

// MARK: - Metric pill

private struct MetricPill: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.accent)
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.black.opacity(0.28))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08))
        )
    }
}

// MARK: - Exercise row (timeline)

private struct ExerciseRow: View {
    let index: Int
    let exercise: PlanExercise
    let isLast: Bool

    private var isTimed: Bool { exercise.isTimed }
    private var isBodyweight: Bool { exercise.isBodyweight }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Timeline marker
            Text("\(index)")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(Theme.accent)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Theme.accent.opacity(0.12)))
                .overlay(Circle().strokeBorder(Theme.accent.opacity(0.5), lineWidth: 1))

            VStack(alignment: .leading, spacing: 10) {
                Text(exercise.name)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(exercise.instruction.joined(separator: "\n"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 6) { tags }
                    VStack(alignment: .leading, spacing: 6) { tags }
                }
            }
            .padding(.top, 6)
            .padding(.bottom, isLast ? 0 : 22)

            Spacer(minLength: 0)
        }
        .background(alignment: .leading) {
            if !isLast {
                Rectangle()
                    .fill(LinearGradient(colors: [Theme.accent.opacity(0.45), Theme.stroke], startPoint: .top, endPoint: .bottom))
                    .frame(width: 1.5)
                    .padding(.top, 40)
                    .padding(.bottom, 4)
                    .padding(.leading, 16.25)
            }
        }
    }

    @ViewBuilder
    private var tags: some View {
        Tag(icon: isTimed ? "timer" : "repeat", text: "\(exercise.setCount) × \(exercise.targetLabel)", highlighted: true)
        Tag(icon: "pause.circle", text: exercise.restSeconds == 0 ? "No rest" : "\(exercise.restSeconds)s rest")
        Tag(icon: isBodyweight ? "figure.walk" : "dumbbell.fill", text: isBodyweight ? "Bodyweight" : exercise.equipment)
    }
}

private struct Tag: View {
    let icon: String
    let text: String
    var highlighted = false

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.caption2.weight(.bold))
            Text(text).font(.caption.weight(.semibold)).lineLimit(1)
        }
        .foregroundStyle(highlighted ? Theme.accent : Theme.textSecondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(highlighted ? Theme.accent.opacity(0.12) : Color.white.opacity(0.06))
        )
    }
}

// MARK: - Staggered reveal

private struct Reveal: ViewModifier {
    let appeared: Bool
    let index: Int

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 18)
            .animation(.spring(response: 0.55, dampingFraction: 0.85).delay(Double(index) * 0.06), value: appeared)
    }
}
