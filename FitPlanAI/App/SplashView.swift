//
//  SplashView.swift
//  FitPlanAI
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ScreenContainer {
            BrandLogo(width: 120, height: 120)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview {
    SplashView()
}
