import SwiftUI

@Observable
final class AuthService {
    private let apiClient: APIClient
    private let keychainManager: KeychainManager
    private let appState: AppState

    var isLoading = false
    var errorMessage: String?

    init(apiClient: APIClient, keychainManager: KeychainManager, appState: AppState) {
        self.apiClient = apiClient
        self.keychainManager = keychainManager
        self.appState = appState
    }

    func checkAuthState() async {
        guard keychainManager.getAccessToken() != nil else {
            appState.isAuthenticated = false
            return
        }

        do {
            let profile: ProfileDTO = try await apiClient.get("/profile")
            appState.isAuthenticated = true
            appState.isOnboardingCompleted = profile.onboardingCompleted ?? false
            appState.currentUserId = profile.userId
        } catch {
            appState.isAuthenticated = false
            keychainManager.clearAll()
        }
    }

    func login(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response: AuthResponse = try await apiClient.post(
                "/auth/login",
                body: LoginRequest(email: email, password: password),
                authenticated: false
            )
            keychainManager.saveAccessToken(response.accessToken)
            keychainManager.saveRefreshToken(response.refreshToken)
            keychainManager.saveUserId(response.user.id)
            appState.currentUserId = response.user.id
            appState.isAuthenticated = true
            appState.isOnboardingCompleted = response.onboardingCompleted ?? false
        } catch let error as APIClient.APIError {
            errorMessage = error.message
            throw error
        }
    }

    func register(email: String, password: String, displayName: String?) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response: AuthResponse = try await apiClient.post(
                "/auth/register",
                body: RegisterRequest(email: email, password: password, displayName: displayName),
                authenticated: false
            )
            keychainManager.saveAccessToken(response.accessToken)
            keychainManager.saveRefreshToken(response.refreshToken)
            keychainManager.saveUserId(response.user.id)
            appState.currentUserId = response.user.id
            appState.isAuthenticated = true
            appState.isOnboardingCompleted = false
        } catch let error as APIClient.APIError {
            errorMessage = error.message
            throw error
        }
    }

    func logout() async {
        if let refreshToken = keychainManager.getRefreshToken() {
            let _: SuccessResponse? = try? await apiClient.post(
                "/auth/logout",
                body: RefreshRequest(refreshToken: refreshToken)
            )
        }
        keychainManager.clearAll()
        appState.reset()
    }
}
