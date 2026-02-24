import Foundation

actor APIClient {
    private let baseURL: URL
    private let keychainManager: KeychainManager
    private let session: URLSession
    private var isRefreshing = false

    init(
        baseURL: URL = URL(string: "http://localhost:3000")!,
        keychainManager: KeychainManager,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.keychainManager = keychainManager
        self.session = session
    }

    struct APIError: Error, LocalizedError {
        let statusCode: Int
        let message: String
        var errorDescription: String? { message }
    }

    func request<T: Decodable>(
        _ method: String,
        path: String,
        body: (any Encodable)? = nil,
        authenticated: Bool = true
    ) async throws -> T {
        var urlRequest = URLRequest(url: baseURL.appendingPathComponent(path))
        urlRequest.httpMethod = method
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if authenticated, let token = keychainManager.getAccessToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            urlRequest.httpBody = try JSONEncoder().encode(body)
        }

        let (data, response) = try await session.data(for: urlRequest)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError(statusCode: 0, message: "Invalid response")
        }

        if httpResponse.statusCode == 401 && authenticated {
            // Try token refresh
            if let refreshed = try? await refreshToken() {
                keychainManager.saveAccessToken(refreshed.accessToken)
                keychainManager.saveRefreshToken(refreshed.refreshToken)
                // Retry original request
                urlRequest.setValue("Bearer \(refreshed.accessToken)", forHTTPHeaderField: "Authorization")
                let (retryData, retryResponse) = try await session.data(for: urlRequest)
                guard let retryHttp = retryResponse as? HTTPURLResponse else {
                    throw APIError(statusCode: 0, message: "Invalid response")
                }
                if retryHttp.statusCode >= 400 {
                    throw APIError(statusCode: retryHttp.statusCode, message: "Request failed after token refresh")
                }
                return try JSONDecoder().decode(T.self, from: retryData)
            }
        }

        if httpResponse.statusCode >= 400 {
            let errorBody = try? JSONDecoder().decode([String: String].self, from: data)
            throw APIError(statusCode: httpResponse.statusCode, message: errorBody?["error"] ?? "Request failed")
        }

        return try JSONDecoder().decode(T.self, from: data)
    }

    func get<T: Decodable>(_ path: String, authenticated: Bool = true) async throws -> T {
        try await request("GET", path: path, authenticated: authenticated)
    }

    func post<T: Decodable>(_ path: String, body: (any Encodable)? = nil, authenticated: Bool = true) async throws -> T {
        try await request("POST", path: path, body: body, authenticated: authenticated)
    }

    func put<T: Decodable>(_ path: String, body: (any Encodable)? = nil, authenticated: Bool = true) async throws -> T {
        try await request("PUT", path: path, body: body, authenticated: authenticated)
    }

    func delete(_ path: String, authenticated: Bool = true) async throws {
        let _: EmptyResponse = try await request("DELETE", path: path, authenticated: authenticated)
    }

    private struct TokenRefreshResponse: Decodable {
        let accessToken: String
        let refreshToken: String
    }

    private struct RefreshBody: Encodable {
        let refreshToken: String
    }

    private func refreshToken() async throws -> TokenRefreshResponse {
        guard let refreshToken = keychainManager.getRefreshToken() else {
            throw APIError(statusCode: 401, message: "No refresh token")
        }
        return try await request("POST", path: "/auth/refresh", body: RefreshBody(refreshToken: refreshToken), authenticated: false)
    }
}

struct EmptyResponse: Decodable {}
