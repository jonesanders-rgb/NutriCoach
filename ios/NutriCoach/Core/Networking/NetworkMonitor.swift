import Network
import SwiftUI

@Observable
final class NetworkMonitor {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private weak var appState: AppState?

    init(appState: AppState) {
        self.appState = appState
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.appState?.isConnected = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
