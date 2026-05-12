import SwiftUI

enum FitFlowAppStorageKey {
    static let onboardingFinished = "fitflow.onboarding.finished"
}

/// Chooses onboarding vs main shell; `ContentView` owns `FitFlowStore`.
struct FitFlowRootView: View {
    @AppStorage(FitFlowAppStorageKey.onboardingFinished) private var onboardingFinished = false

    var body: some View {
        Group {
            if onboardingFinished {
                ContentView()
            } else {
                OnboardingFlowView(isFinished: $onboardingFinished)
            }
        }
    }
}

#Preview("Root") {
    FitFlowRootView()
}
