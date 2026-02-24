import SwiftUI

@Observable
final class NutritionService {
    private let apiClient: APIClient

    var isLoading = false
    var errorMessage: String?

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func parseText(_ text: String, mealType: MealType? = nil) async throws -> FoodParseResponse {
        try await apiClient.post("/food-log/parse", body: FoodParseRequest(text: text, mealType: mealType?.rawValue))
    }

    func createEntry(_ request: FoodEntryRequest) async throws -> FoodEntryDTO {
        try await apiClient.post("/food-log/entries", body: request)
    }

    func getEntries(for date: String) async throws -> [FoodEntryDTO] {
        try await apiClient.get("/food-log/entries?date=\(date)")
    }

    func deleteEntry(id: String) async throws {
        try await apiClient.delete("/food-log/entries/\(id)")
    }

    func searchFood(query: String) async throws -> [BarcodeProductDTO] {
        try await apiClient.get("/food-log/search?q=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query)")
    }

    func getDailySummary(date: String? = nil) async throws -> DailyAnalyticsDTO {
        let path = date != nil ? "/analytics/daily?date=\(date!)" : "/analytics/daily"
        return try await apiClient.get(path)
    }

    func getWeeklySummary() async throws -> WeeklyAnalyticsDTO {
        try await apiClient.get("/analytics/weekly")
    }

    func getTrends() async throws -> TrendsDTO {
        try await apiClient.get("/analytics/trends")
    }

    func getAdherence() async throws -> AdherenceDTO {
        try await apiClient.get("/analytics/adherence")
    }
}
