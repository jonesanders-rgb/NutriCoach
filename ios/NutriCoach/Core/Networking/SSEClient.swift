import Foundation

@Observable
final class SSEClient {
    private var task: URLSessionDataTask?
    private let session: URLSession
    var onEvent: ((String, String) -> Void)?

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = TimeInterval(Int.max)
        self.session = URLSession(configuration: config)
    }

    func connect(url: URL, token: String) {
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")

        task = session.dataTask(with: request) { [weak self] data, _, error in
            guard let data, let text = String(data: data, encoding: .utf8) else { return }
            self?.parseSSE(text)
        }
        task?.resume()
    }

    func disconnect() {
        task?.cancel()
        task = nil
    }

    private func parseSSE(_ text: String) {
        let lines = text.components(separatedBy: "\n")
        var eventType = "message"
        var eventData = ""

        for line in lines {
            if line.hasPrefix("event:") {
                eventType = String(line.dropFirst(6)).trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("data:") {
                eventData = String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces)
            } else if line.isEmpty && !eventData.isEmpty {
                onEvent?(eventType, eventData)
                eventType = "message"
                eventData = ""
            }
        }
    }
}
