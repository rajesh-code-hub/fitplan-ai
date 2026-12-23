//
//  Layout.swift
//  FitPlanAI
//
//  Screen-level building blocks shared by every tab.
//

import SwiftUI

/// Ambient background + scrolling, width-limited content column.
struct ScreenContainer<Content: View>: View {
    var spacing: CGFloat = 28
    @ViewBuilder var content: Content

    var body: some View {

        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                AmbientBackground()
            }
    }
}

struct BrandLogo:View {
    let width: CGFloat
    let height: CGFloat
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.aiGradient)
            Image(systemName: "bolt.heart.fill")
                .font(.system(size: width * 0.4, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(width: width, height: height)
        .shadow(color: Theme.violet.opacity(0.5), radius: 12, y: 4)
    }
}
/// Logo, wordmark and today's date.
struct BrandBar: View {
    var body: some View {
        HStack(spacing: 10) {
            BrandLogo(width: 38, height: 38)

            HStack(spacing: 6) {
                Text("FitPlan")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(Theme.textPrimary)
                Badge(text: "AI", tint: Theme.accent)
            }

            Spacer()

            Text(Date.now, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(Theme.surfaceRaised))
                .overlay(Capsule().strokeBorder(Theme.stroke))
        }
    }
}

struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
        }
        .glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel("Back")
    }
}

/// Large screen title with optional eyebrow and subtitle.
struct ScreenHeader: View {
    var eyebrow: String? = nil
    let title: String
    var subtitle: String? = nil
    var onBack: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                if let onBack {
                    BackButton(action: onBack)
                        .padding(.leading, 5)
                }

                if let eyebrow {
                    Text(eyebrow)
                        .font(.caption.weight(.heavy))
                        .tracking(1.2)
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.accent)
                }

            }
            Group {
                Text(title)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(.title3.weight(.medium))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, onBack != nil ? 20 : 0)

        }
    }
}

/// Centered icon + message card for empty screens.
struct EmptyStateCard<Actions: View>: View {
    let icon: String
    let title: String
    let message: String
    @ViewBuilder var actions: Actions

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 46))
                .foregroundStyle(Theme.accent, Theme.accent.opacity(0.15))
            Text(title)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
            Text(message)
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            actions
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .premiumCard(padding: 24)
    }
}

extension EmptyStateCard where Actions == EmptyView {
    init(icon: String, title: String, message: String) {
        self.init(icon: icon, title: title, message: message) { EmptyView() }
    }
}

/// Small capsule tag with an icon.
struct InfoTag: View {
    let icon: String
    let text: String
    var tint: Color? = nil

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.caption2.weight(.bold))
            Text(text).font(.caption.weight(.semibold)).lineLimit(1)
        }
        .foregroundStyle(tint ?? Theme.textSecondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill((tint ?? .white).opacity(tint == nil ? 0.06 : 0.12)))
    }
}
