import SwiftUI

@Observable
final class DependencyContainer {
    let appState: AppState
    let apiClient: APIClient
    let keychainManager: KeychainManager
    let authService: AuthService
    let nutritionService: NutritionService
    let barcodeService: BarcodeService
    let photoAnalysisService: PhotoAnalysisService
    let mealPlanService: MealPlanService
    let suggestionService: SuggestionService
    let networkMonitor: NetworkMonitor

    init(appState: AppState) {
        self.appState = appState
        self.keychainManager = KeychainManager()
        self.apiClient = APIClient(keychainManager: keychainManager)
        self.authService = AuthService(apiClient: apiClient, keychainManager: keychainManager, appState: appState)
        self.nutritionService = NutritionService(apiClient: apiClient)
        self.barcodeService = BarcodeService(apiClient: apiClient)
        self.photoAnalysisService = PhotoAnalysisService(apiClient: apiClient)
        self.mealPlanService = MealPlanService(apiClient: apiClient)
        self.suggestionService = SuggestionService(apiClient: apiClient)
        self.networkMonitor = NetworkMonitor(appState: appState)
    }
}
