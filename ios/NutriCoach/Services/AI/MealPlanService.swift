import SwiftUI

@Observable
final class MealPlanService {
    private let apiClient: APIClient

    var isGenerating = false

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func generatePlan() async throws -> MealPlanGenerateResponse {
        isGenerating = true
        defer { isGenerating = false }
        return try await apiClient.post("/meal-plans/generate")
    }

    func getPlan(id: String) async throws -> MealPlanDTO {
        try await apiClient.get("/meal-plans/\(id)")
    }

    func listPlans() async throws -> [MealPlanDTO] {
        try await apiClient.get("/meal-plans")
    }

    func swapMeal(planId: String, mealId: String) async throws -> SuccessResponse {
        try await apiClient.post("/meal-plans/\(planId)/meals/\(mealId)/swap")
    }
}
