//
//  APIClient.swift
//  GozPay
//
//  Central API client for all network requests
//

import Foundation

// MARK: - API Configuration
enum APIEnvironment {
    case development
    case staging
    case production
    
    var baseURL: String {
        switch self {
        case .development: return "https://api-dev.airx.app/v1"
        case .staging: return "https://api-staging.airx.app/v1"
        case .production: return "https://api.airx.app/v1"
        }
    }
}

// MARK: - API Errors
enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case forbidden
    case notFound
    case rateLimited
    case serverError(Int)
    case decodingError(Error)
    case networkError(Error)
    case validationError(String)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid response from server"
        case .unauthorized: return "Session expired. Please sign in again."
        case .forbidden: return "You don't have permission to perform this action"
        case .notFound: return "Resource not found"
        case .rateLimited: return "Too many requests. Please try again later."
        case .serverError(let code): return "Server error (\(code)). Please try again."
        case .decodingError: return "Failed to process server response"
        case .networkError: return "Network connection error. Please check your connection."
        case .validationError(let message): return message
        case .unknown: return "An unexpected error occurred"
        }
    }
}

// MARK: - HTTP Method
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

// MARK: - API Response Wrapper
struct APIResponse<T: Decodable>: Decodable {
    let success: Bool
    let data: T?
    let message: String?
    let errors: [String]?
}

struct PaginatedResponse<T: Decodable>: Decodable {
    let items: [T]
    let page: Int
    let pageSize: Int
    let totalItems: Int
    let totalPages: Int
}

// MARK: - Token Storage
actor TokenStorage {
    static let shared = TokenStorage()
    
    private var accessToken: String?
    private var refreshToken: String?
    
    private let accessTokenKey = "com.airx.accessToken"
    private let refreshTokenKey = "com.airx.refreshToken"
    
    init() {
        // Load tokens from Keychain on init
        self.accessToken = KeychainHelper.read(key: accessTokenKey)
        self.refreshToken = KeychainHelper.read(key: refreshTokenKey)
    }
    
    func getAccessToken() -> String? {
        return accessToken
    }
    
    func getRefreshToken() -> String? {
        return refreshToken
    }
    
    func store(accessToken: String, refreshToken: String) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        KeychainHelper.save(key: accessTokenKey, value: accessToken)
        KeychainHelper.save(key: refreshTokenKey, value: refreshToken)
    }
    
    func clear() {
        accessToken = nil
        refreshToken = nil
        KeychainHelper.delete(key: accessTokenKey)
        KeychainHelper.delete(key: refreshTokenKey)
    }
}

// MARK: - Keychain Helper
enum KeychainHelper {
    static func save(key: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    static func read(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - API Client
actor APIClient {
    static let shared = APIClient()
    
    private let session: URLSession
    private let environment: APIEnvironment
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    init(environment: APIEnvironment = .production) {
        self.environment = environment
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        config.httpAdditionalHeaders = [
            "Content-Type": "application/json",
            "Accept": "application/json",
            "X-Platform": "ios",
            "X-App-Version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        ]
        self.session = URLSession(configuration: config)
        
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        self.encoder = JSONEncoder()
        self.encoder.dateEncodingStrategy = .iso8601
        self.encoder.keyEncodingStrategy = .convertToSnakeCase
    }
    
    // MARK: - Core Request
    func request<T: Decodable>(
        endpoint: String,
        method: HTTPMethod = .get,
        body: Encodable? = nil,
        queryItems: [URLQueryItem]? = nil,
        requiresAuth: Bool = true
    ) async throws -> T {
        guard var urlComponents = URLComponents(string: "\(environment.baseURL)\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        if let queryItems {
            urlComponents.queryItems = queryItems
        }
        
        guard let url = urlComponents.url else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        
        // Add auth token
        if requiresAuth {
            if let token = await TokenStorage.shared.getAccessToken() {
                request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            } else {
                throw APIError.unauthorized
            }
        }
        
        // Encode body
        if let body {
            request.httpBody = try encoder.encode(body)
        }
        
        // Execute request
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        // Handle status codes
        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401:
            // Attempt token refresh
            if requiresAuth {
                try await refreshAccessToken()
                return try await self.request(
                    endpoint: endpoint,
                    method: method,
                    body: body,
                    queryItems: queryItems,
                    requiresAuth: true
                )
            }
            throw APIError.unauthorized
        case 403:
            throw APIError.forbidden
        case 404:
            throw APIError.notFound
        case 429:
            throw APIError.rateLimited
        case 422:
            // Validation error
            if let apiResponse = try? decoder.decode(APIResponse<EmptyResponse>.self, from: data) {
                throw APIError.validationError(apiResponse.message ?? "Validation failed")
            }
            throw APIError.validationError("Validation failed")
        case 500...599:
            throw APIError.serverError(httpResponse.statusCode)
        default:
            throw APIError.unknown
        }
        
        // Decode response
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }
    
    // MARK: - Token Refresh
    private func refreshAccessToken() async throws {
        guard let refreshToken = await TokenStorage.shared.getRefreshToken() else {
            throw APIError.unauthorized
        }
        
        let body = RefreshTokenRequest(refreshToken: refreshToken)
        let response: AuthTokenResponse = try await request(
            endpoint: "/auth/refresh",
            method: .post,
            body: body,
            requiresAuth: false
        )
        
        await TokenStorage.shared.store(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken
        )
    }
    
    // MARK: - Multipart Upload
    func upload(
        endpoint: String,
        fileData: Data,
        fileName: String,
        mimeType: String,
        additionalFields: [String: String]? = nil
    ) async throws -> UploadResponse {
        guard let url = URL(string: "\(environment.baseURL)\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        if let token = await TokenStorage.shared.getAccessToken() {
            request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        var bodyData = Data()
        
        // Add additional fields
        if let fields = additionalFields {
            for (key, value) in fields {
                bodyData.append("--\(boundary)\r\n".data(using: .utf8)!)
                bodyData.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
                bodyData.append("\(value)\r\n".data(using: .utf8)!)
            }
        }
        
        // Add file
        bodyData.append("--\(boundary)\r\n".data(using: .utf8)!)
        bodyData.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        bodyData.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        bodyData.append(fileData)
        bodyData.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = bodyData
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
        
        return try decoder.decode(UploadResponse.self, from: data)
    }
}

// MARK: - Supporting Types
struct EmptyResponse: Decodable {}

struct RefreshTokenRequest: Encodable {
    let refreshToken: String
}

struct UploadResponse: Decodable {
    let id: String
    let url: String?
    let status: String
}
