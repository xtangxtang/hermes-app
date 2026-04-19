import Foundation

enum KBError: LocalizedError {
    case networkError(String)
    case unauthorized
    case notFound
    case serverError(String)
    case decodingError(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let msg): return "Network error: \(msg)"
        case .unauthorized: return "Invalid API token"
        case .notFound: return "Resource not found"
        case .serverError(let msg): return "Server error: \(msg)"
        case .decodingError(let msg): return "Decoding error: \(msg)"
        }
    }
}

class KBAPIService: ObservableObject {
    let baseURL: String
    let token: String
    private let session: URLSession
    
    init(baseURL: String, token: String) {
        self.baseURL = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        self.token = token
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
    }
    
    private func request<T: Decodable>(_ path: String) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw KBError.networkError("Invalid URL")
        }
        var request = URLRequest(url: url)
        request.setValue(token, forHTTPHeaderField: "x-token")
        
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw KBError.networkError("No response")
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(T.self, from: data)
        case 401:
            throw KBError.unauthorized
        case 404:
            throw KBError.notFound
        default:
            if let error = String(data: data, encoding: .utf8) {
                throw KBError.serverError(error)
            }
            throw KBError.serverError("HTTP \(httpResponse.statusCode)")
        }
    }
    
    // MARK: - Knowledge Base
    
    func getKBTree() async throws -> [FileNode] {
        struct TreeResponse: Decodable {
            let tree: [FileNode]
        }
        let response: TreeResponse = try await request("/api/kb/tree")
        return response.tree
    }
    
    func getKBFile(path: String) async throws -> KBFile {
        struct FileResponse: Decodable {
            let path: String
            let name: String
            let content: String
            let frontmatter: [String: AnyCodable]?
            let size: Int
        }
        let encodedPath = path.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? path
        let response: FileResponse = try await request("/api/kb/file?path=\(encodedPath)")
        return KBFile(
            path: response.path,
            name: response.name,
            content: response.content,
            frontmatter: response.frontmatter,
            size: response.size
        )
    }
    
    func searchKB(query: String, type: String = "content", path: String? = nil) async throws -> [SearchResult] {
        struct SearchResponse: Decodable {
            let results: [SearchResult]
        }
        
        let url = URL(string: "\(baseURL)/api/kb/search")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(token, forHTTPHeaderField: "x-token")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        var body: [String: Any] = ["query": query, "type": type]
        if let path = path { body["path"] = path }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw KBError.serverError("Search failed")
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let decoded = try decoder.decode(SearchResponse.self, from: data)
        return decoded.results
    }
    
    func getSessions(limit: Int = 20) async throws -> [SessionInfo] {
        struct SessionResponse: Decodable {
            let sessions: [SessionInfo]
        }
        let response: SessionResponse = try await request("/api/kb/sessions?limit=\(limit)")
        return response.sessions
    }
    
    func getStatus() async throws -> KBStatus {
        try await request("/api/status")
    }
    
    // MARK: - Terminal
    
    func executeCommand(_ command: String, workdir: String? = nil, timeout: Int = 30) async throws -> TerminalResponse {
        let url = URL(string: "\(baseURL)/api/terminal")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(token, forHTTPHeaderField: "x-token")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        var body: [String: Any] = ["command": command, "timeout": timeout]
        if let workdir = workdir { body["workdir"] = workdir }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw KBError.serverError("Command execution failed")
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(TerminalResponse.self, from: data)
    }
}
