import SwiftUI

@MainActor
class KBTreeViewModel: ObservableObject {
    @Published var tree: [FileNode] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var selectedFile: KBFile?
    @Published var searchResults: [SearchResult] = []
    @Published var isSearching = false
    @Published var searchText = ""
    @Published var showSearch = false
    
    private let api: KBAPIService
    
    init(api: KBAPIService) {
        self.api = api
    }
    
    func loadTree() async {
        isLoading = true
        error = nil
        do {
            tree = try await api.getKBTree()
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func loadFile(path: String) async {
        isLoading = true
        error = nil
        do {
            selectedFile = try await api.getKBFile(path: path)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func search(query: String) async {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        isSearching = true
        do {
            searchResults = try await api.searchKB(query: query)
        } catch {
            self.error = error.localizedDescription
        }
        isSearching = false
    }
}

@MainActor
class TerminalViewModel: ObservableObject {
    @Published var output = ""
    @Published var command = ""
    @Published var isLoading = false
    @Published var error: String?
    
    private let api: KBAPIService
    
    init(api: KBAPIService) {
        self.api = api
    }
    
    func execute(_ cmd: String) async {
        guard !cmd.isEmpty else { return }
        isLoading = true
        error = nil
        do {
            let response = try await api.executeCommand(cmd)
            output += "$ \(cmd)\n"
            if !response.output.isEmpty {
                output += response.output
            }
            if let err = response.error, !err.isEmpty {
                output += err
            }
            output += "\n"
        } catch {
            self.error = error.localizedDescription
            output += "$ \(cmd)\nError: \(error.localizedDescription)\n\n"
        }
        isLoading = false
    }
    
    func clear() {
        output = ""
    }
}

@MainActor
class SessionViewModel: ObservableObject {
    @Published var sessions: [SessionInfo] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let api: KBAPIService
    
    init(api: KBAPIService) {
        self.api = api
    }
    
    func loadSessions() async {
        isLoading = true
        error = nil
        do {
            sessions = try await api.getSessions()
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}
