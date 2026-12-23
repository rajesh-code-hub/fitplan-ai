//
//  FitPlanAIApp.swift
//  FitPlanAI
//

import SwiftUI

@main
struct FitPlanAIApp: App {
    private let dependencies = AppDependencies(container: Persistence.makeContainer())
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView()
                        .transition(.opacity)
                } else {
                    HomeScreen(dependencies: dependencies)
                        .preferredColorScheme(.dark)
                        .tint(Theme.accent)
                        .transition(.opacity)
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(1.5))
                withAnimation(.easeInOut(duration: 0.4)) {
                    showSplash = false
                }
            }
        }
    }
}
