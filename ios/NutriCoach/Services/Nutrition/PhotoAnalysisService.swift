import SwiftUI

@Observable
final class PhotoAnalysisService {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func analyzePhoto(imageData: Data) async throws -> FoodParseResponse {
        // For MVP, send base64 encoded image
        let base64 = imageData.base64EncodedString()
        return try await apiClient.post("/food-log/photo", body: ["image": base64])
    }
}
