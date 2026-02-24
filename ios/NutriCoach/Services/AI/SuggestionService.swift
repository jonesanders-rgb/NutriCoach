import SwiftUI

@Observable
final class SuggestionService {
    private let apiClient: APIClient

    var suggestions: [SuggestionDTO] = []

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchSuggestions() async throws {
        suggestions = try await apiClient.get("/suggestions")
    }

    func markRead(id: String) async throws {
        let _: SuccessResponse = try await apiClient.put("/suggestions/\(id)/read")
    }

    func dismiss(id: String) async throws {
        let _: SuccessResponse = try await apiClient.put("/suggestions/\(id)/dismiss")
        suggestions.removeAll { $0.id == id }
    }
}
