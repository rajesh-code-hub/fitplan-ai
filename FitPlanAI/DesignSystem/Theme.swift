//
//  Theme.swift
//  FitPlanAI
//
//  Design system: colors, gradients and reusable styles.
//

import SwiftUI

enum Theme {
    // Surfaces
    static let background     = Color(hex: 0x09090D)
    static let surface        = Color(hex: 0x14141B)
    static let surfaceRaised  = Color(hex: 0x1D1D26)
    static let stroke         = Color.white.opacity(0.08)

    // Brand
    static let accent         = Color(hex: 0xC8FF3E)   // volt lime
    static let accentDeep     = Color(hex: 0x8FE000)
    static let violet         = Color(hex: 0x8C6CFF)
    static let sky            = Color(hex: 0x4FA3FF)
    static let coral          = Color(hex: 0xFF6B5B)
    static let amber          = Color(hex: 0xFFB547)

    // Text
    static let textPrimary    = Color.white
    static let textSecondary  = Color.white.opacity(0.64)
    static let textTertiary   = Color.white.opacity(0.40)

    // Gradients
    static let accentGradient = LinearGradient(
        colors: [accent, accentDeep],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let aiGradient = LinearGradient(
        colors: [violet, sky],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let cardStroke = LinearGradient(
        colors: [.white.opacity(0.16), .white.opacity(0.03)],
        startPoint: .top, endPoint: .bottom
    )

    static let corner: CGFloat = 26
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue:  Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

// MARK: - Background

struct AmbientBackground: View {
    var body: some View {
        ZStack {
            Theme.background
            RadialGradient(
                colors: [Theme.violet.opacity(0.32), .clear],
                center: .topTrailing, startRadius: 0, endRadius: 460
            )
            RadialGradient(
                colors: [Theme.accent.opacity(0.10), .clear],
                center: .topLeading, startRadius: 0, endRadius: 380
            )
            RadialGradient(
                colors: [Theme.sky.opacity(0.10), .clear],
                center: .bottom, startRadius: 0, endRadius: 520
            )
        }
        .ignoresSafeArea()
    }
}

// MARK: - Card

struct PremiumCard: ViewModifier {
    var padding: CGFloat = 20
    var tint: Color? = nil

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                    .fill(Theme.surface.opacity(0.88))
                    .overlay {
                        if let tint {
                            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                                .fill(tint.opacity(0.08))
                        }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                            .strokeBorder(
                                tint.map { AnyShapeStyle($0.opacity(0.35)) } ?? AnyShapeStyle(Theme.cardStroke),
                                lineWidth: 1
                            )
                    }
            }
    }
}

extension View {
    func premiumCard(padding: CGFloat = 20, tint: Color? = nil) -> some View {
        modifier(PremiumCard(padding: padding, tint: tint))
    }
}

// MARK: - Buttons

struct GlowButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded, weight: .bold))
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(Theme.accentGradient, in: Capsule())
            .overlay(Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 1).blendMode(.overlay))
            .shadow(color: Theme.accent.opacity(isEnabled ? 0.45 : 0), radius: 22, y: 10)
            .opacity(isEnabled ? 1 : 0.35)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct SubtleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Capsule().fill(Theme.surfaceRaised))
            .overlay(Capsule().strokeBorder(Theme.stroke))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
