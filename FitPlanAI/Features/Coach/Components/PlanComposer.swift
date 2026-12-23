//
//  PlanComposer.swift
//  FitPlanAI
//
//  Prompt box + suggestions that ask the on-device model for a new plan.
//

import SwiftUI

struct PlanComposer: View {
    @Bindable var viewModel: CoachViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Build a new plan")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Badge(text: "On-device", icon: "lock.fill", tint: Theme.violet)
            }

            if let message = viewModel.unavailableMessage {
                Label(message, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(Theme.amber)
                    .fixedSize(horizontal: false, vertical: true)
            }

            TextField(
                "Describe your workout",
                text: $viewModel.prompt,
                prompt: Text("Time, equipment, goals, anything sore…").foregroundStyle(Theme.textTertiary),
                axis: .vertical
            )
            .textFieldStyle(.plain)
            .foregroundStyle(Theme.textPrimary)
            .tint(Theme.accent)
            .lineLimit(3...6)
            .focused($focused)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.black.opacity(0.35))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(focused ? Theme.accent.opacity(0.7) : Theme.stroke, lineWidth: 1)
            )
            .animation(.easeOut(duration: 0.2), value: focused)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.suggestions, id: \.self) { s in
                        SuggestionChip(icon: s.icon, title: s.title, isSelected: viewModel.prompt == s.title) {
                            viewModel.selectSuggestion(s)
                        }
                    }
                }
            }

            if let error = viewModel.errorMessage {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(.footnote)
                    .foregroundStyle(Theme.coral)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                focused = false
                Task { await viewModel.generatePlan() }
            } label: {
                HStack(spacing: 8) {
                    if viewModel.isGenerating {
                        ProgressView().controlSize(.small)
                    } else {
                        Image(systemName: "sparkles")
                    }
                    Text(viewModel.isGenerating ? "Generating…" : "Generate plan")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(SubtleButtonStyle())
            .disabled(!viewModel.canGenerate)
        }
        .premiumCard()
    }
}
