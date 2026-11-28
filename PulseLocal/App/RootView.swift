import SwiftUI

private enum RootStage {
    case launch
    case onboarding
    case app
}

@MainActor
struct RootView: View {
    @AppStorage("didCompleteOnboarding") private var didCompleteOnboarding = false
    @State private var stage: RootStage = .launch
    @StateObject private var model = DashboardModel()

    var body: some View {
        ZStack {
            switch stage {
            case .launch:
                LaunchView()
                    .transition(.opacity)
            case .onboarding:
                OnboardingView {
                    didCompleteOnboarding = true
                    withAnimation(.easeInOut(duration: 0.35)) {
                        stage = .app
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            case .app:
                AppShellView(model: model)
                    .transition(.opacity)
            }
        }
        .task {
            guard stage == .launch else { return }
            try? await Task.sleep(for: .seconds(1.8))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.45)) {
                stage = didCompleteOnboarding ? .app : .onboarding
            }
        }
    }
}
