import SwiftUI
import Network

@Observable
final class AppState {
    var isAuthenticated = false
    var isOnboardingCompleted = false
    var isLoading = true
    var currentUserId: String?
    var isConnected = true

    func reset() {
        isAuthenticated = false
        isOnboardingCompleted = false
        currentUserId = nil
    }
}
