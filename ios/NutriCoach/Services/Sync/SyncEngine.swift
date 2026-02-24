import SwiftUI
import SwiftData

@Observable
final class SyncEngine {
    private let apiClient: APIClient
    private let deviceId: String
    var lastSyncedAt: Date?
    var isSyncing = false

    init(apiClient: APIClient) {
        self.apiClient = apiClient
        self.deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
    }

    func pushPendingEntries(entries: [FoodEntryModel]) async throws {
        guard !entries.isEmpty else { return }
        isSyncing = true
        defer { isSyncing = false }

        let syncEntries = entries.map { entry in
            SyncEntryRequest(
                clientId: entry.id,
                name: entry.name,
                calories: entry.calories,
                proteinG: entry.proteinG,
                carbsG: entry.carbsG,
                fatG: entry.fatG,
                source: entry.source,
                loggedAt: ISO8601DateFormatter().string(from: entry.loggedAt)
            )
        }

        let response: SyncPushResponse = try await apiClient.post(
            "/sync/push",
            body: SyncPushRequest(deviceId: deviceId, entries: syncEntries)
        )

        // Update sync status on entries
        for mapping in response.synced {
            if let entry = entries.first(where: { $0.id == mapping.clientId }) {
                entry.syncStatus = SyncStatus.synced.rawValue
            }
        }

        if let timestamp = ISO8601DateFormatter().date(from: response.serverTimestamp) {
            lastSyncedAt = timestamp
        }
    }

    func pullChanges() async throws -> [FoodEntryDTO] {
        isSyncing = true
        defer { isSyncing = false }

        let since = lastSyncedAt.map { ISO8601DateFormatter().string(from: $0) } ?? ""
        let response: SyncPullResponse = try await apiClient.get(
            "/sync/pull?deviceId=\(deviceId)&since=\(since)"
        )

        if let timestamp = ISO8601DateFormatter().date(from: response.serverTimestamp) {
            lastSyncedAt = timestamp
        }

        return response.entries
    }
}
