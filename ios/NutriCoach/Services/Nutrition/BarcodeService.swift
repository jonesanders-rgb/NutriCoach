import SwiftUI

@Observable
final class BarcodeService {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func lookupBarcode(_ code: String) async throws -> BarcodeProductDTO {
        try await apiClient.get("/food-log/barcode/\(code)")
    }
}
