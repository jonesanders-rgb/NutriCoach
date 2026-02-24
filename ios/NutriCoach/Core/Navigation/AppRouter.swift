import SwiftUI

struct AppRouter: View {
    let appState: AppState
    let dependencies: DependencyContainer

    var body: some View {
        Group {
            if appState.isLoading {
                LaunchScreenView()
            } else if !appState.isAuthenticated {
                LoginView(authService: dependencies.authService)
            } else if !appState.isOnboardingCompleted {
                OnboardingContainerView(
                    apiClient: dependencies.apiClient,
                    appState: appState
                )
            } else {
                MainTabView(dependencies: dependencies)
            }
        }
        .task {
            await dependencies.authService.checkAuthState()
            appState.isLoading = false
        }
    }
}

struct LaunchScreenView: View {
    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Theme.Colors.primary)
                Text("NutriCoach")
                    .font(Theme.Fonts.largeTitle)
                    .foregroundStyle(Theme.Colors.textPrimary)
                ProgressView()
                    .tint(Theme.Colors.primary)
            }
        }
    }
}
