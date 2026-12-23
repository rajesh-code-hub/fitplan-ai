//
//  Components.swift
//  FitPlanAI
//
//  Small reusable building blocks.
//

import SwiftUI

// MARK: - Section header
struct SectionHeader: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
    }
}

// MARK: - Badge

struct Badge: View {
    let text: String
    var icon: String? = nil
    var tint: Color = Theme.accent

    var body: some View {
        HStack(spacing: 5) {
            if let icon { Image(systemName: icon).font(.caption2.weight(.bold)) }
            Text(text).font(.caption2.weight(.heavy)).tracking(0.8)
        }
        .textCase(.uppercase)
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(tint.opacity(0.14)))
        .overlay(Capsule().strokeBorder(tint.opacity(0.28)))
    }
}

// MARK: - Stat tile

struct StatTile: View {
    let icon: String
    let value: String
    let unit: String
    let label: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(tint.opacity(0.15), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(value)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .contentTransition(.numericText())
                    Text(unit)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.textSecondary)
                }
                Text(label)
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .premiumCard(padding: 16)
    }
}

// MARK: - Suggestion chip

struct SuggestionChip: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(isSelected ? Color.black : Theme.accent)
                Text(title)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(isSelected ? Color.black : Theme.textPrimary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule().fill(isSelected ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Theme.surfaceRaised))
            )
            .overlay(Capsule().strokeBorder(Theme.stroke))
            .animation(.easeOut(duration: 0.2), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Weekly activity strip

struct ActivityStrip: View {
    /// Day offsets (0 = today) that have at least one session.
    let activeOffsets: Set<Int>

    private var days: [(label: String, active: Bool, isToday: Bool)] {
        (0..<7).reversed().map { offset in
            let date = Calendar.current.date(byAdding: .day, value: -offset, to: .now) ?? .now
            let label = date.formatted(.dateTime.weekday(.narrow))
            let active = activeOffsets.contains(offset)
            return (label, active, offset == 0)
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(day.active ? AnyShapeStyle(Theme.accentGradient) : AnyShapeStyle(Color.white.opacity(0.06)))
                        if day.active {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.heavy))
                                .foregroundStyle(.black)
                        }
                        if day.isToday {
                            Circle().strokeBorder(Theme.accent.opacity(0.8), style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                        }
                    }
                    .frame(width: 30, height: 30)

                    Text(day.label)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(day.isToday ? Theme.accent : Theme.textTertiary)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Skeleton (loading)

struct SkeletonBlock: View {
    var height: CGFloat = 14
    var width: CGFloat? = nil

    var body: some View {
        RoundedRectangle(cornerRadius: height / 2, style: .continuous)
            .fill(Color.white.opacity(0.08))
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
            .phaseAnimator([false, true]) { content, phase in
                content.opacity(phase ? 1 : 0.4)
            } animation: { _ in
                .easeInOut(duration: 0.9)
            }
    }
}
