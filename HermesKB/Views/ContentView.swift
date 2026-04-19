import SwiftUI

// MARK: - Main App

struct HermesKBApp: App {
    @StateObject private var settings = SettingsStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
        }
    }
}

// MARK: - Content View (Tab Bar)

struct ContentView: View {
    @EnvironmentObject var settings: SettingsStore
    @State private var showSetup = false
    
    var body: some View {
        Group {
            if !settings.isConfigured || showSetup {
                SettingsView(showSetup: $showSetup)
            } else {
                MainTabView(showSetup: $showSetup)
            }
        }
        .onAppear {
            showSetup = !settings.isConfigured
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var settings: SettingsStore
    @Binding var showSetup: Bool
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                KBTreeView()
                    .environmentObject(KBTreeViewModel(api: settings.apiService))
            }
            .tabItem {
                Label("Knowledge", systemImage: "book")
            }
            .tag(0)
            
            NavigationStack {
                TerminalView()
                    .environmentObject(TerminalViewModel(api: settings.apiService))
            }
            .tabItem {
                Label("Terminal", systemImage: "terminal")
            }
            .tag(1)
            
            NavigationStack {
                SessionsView()
                    .environmentObject(SessionViewModel(api: settings.apiService))
            }
            .tabItem {
                Label("Sessions", systemImage: "clock.arrow.circlepath")
            }
            .tag(2)
            
            NavigationStack {
                SettingsView(showSetup: $showSetup)
            }
            .tabItem {
                Label("Settings", systemImage: "gear")
            }
            .tag(3)
        }
    }
}

// MARK: - Knowledge Base Tree View

struct KBTreeView: View {
    @EnvironmentObject var viewModel: KBTreeViewModel
    @State private var expandedDirs: Set<String> = []
    
    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.tree.isEmpty {
                ProgressView("Loading knowledge base...")
            } else if let error = viewModel.error {
                ContentUnavailableView(
                    "Error",
                    systemImage: "exclamationmark.triangle",
                    description: Text(error)
                )
            } else {
                VStack(spacing: 0) {
                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search knowledge base...", text: $viewModel.searchText)
                            .textFieldStyle(.plain)
                            .onSubmit {
                                Task { await viewModel.search(query: viewModel.searchText) }
                            }
                        if !viewModel.searchText.isEmpty {
                            Button {
                                viewModel.searchText = ""
                                viewModel.searchResults = []
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    if !viewModel.searchResults.isEmpty {
                        // Search results
                        List(viewModel.searchResults) { result in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(result.name)
                                    .font(.headline)
                                Text(result.path)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                if let snippet = result.snippet {
                                    Text(snippet)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                Task { await viewModel.loadFile(path: result.path) }
                            }
                        }
                        .listStyle(.plain)
                    } else {
                        // File tree
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 0) {
                                ForEach(viewModel.tree) { node in
                                    FileTreeNodeView(
                                        node: node,
                                        expandedDirs: $expandedDirs,
                                        viewModel: viewModel
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
        }
        .navigationTitle("Knowledge Base")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadTree()
        }
        .sheet(item: $viewModel.selectedFile) { file in
            FileDetailView(file: file)
        }
    }
}

// MARK: - File Tree Node

struct FileTreeNodeView: View {
    let node: FileNode
    @Binding var expandedDirs: Set<String>
    @ObservedObject var viewModel: KBTreeViewModel
    
    var isExpanded: Bool {
        expandedDirs.contains(node.path)
    }
    
    var body: some View {
        Group {
            Button {
                if node.isDirectory {
                    if isExpanded {
                        expandedDirs.remove(node.path)
                    } else {
                        expandedDirs.insert(node.path)
                    }
                } else {
                    Task { await viewModel.loadFile(path: node.path) }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: iconForNode)
                        .foregroundColor(node.isDirectory ? .blue : .orange)
                        .frame(width: 20)
                    Text(node.name)
                        .font(.system(size: node.isDirectory ? 15 : 14))
                    Spacer()
                    if node.isDirectory, let children = node.children, !children.isEmpty {
                        Text("\(children.count)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 6)
                .padding(.leading, indent)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            if isExpanded, let children = node.children {
                ForEach(children) { child in
                    FileTreeNodeView(
                        node: child,
                        expandedDirs: $expandedDirs,
                        viewModel: viewModel
                    )
                }
            }
        }
    }
    
    var iconForNode: String {
        if node.isDirectory {
            return isExpanded ? "folder.fill" : "folder"
        }
        return "doc.text"
    }
    
    var indent: CGFloat {
        let depth = node.path.split(separator: "/").count
        return CGFloat(depth - 1) * 16
    }
}

// MARK: - File Detail View

struct FileDetailView: View {
    let file: KBFile
    @Environment(\.dismiss) var dismiss
    @State private var showRaw = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Metadata
                    if let description = file.description {
                        Text(description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    if !file.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(file.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.15))
                                        .foregroundColor(.blue)
                                        .cornerRadius(4)
                                }
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Content
                    if showRaw {
                        Text(file.content)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                    } else {
                        MarkdownView(content: file.content)
                    }
                }
                .padding()
            }
            .navigationTitle(file.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(showRaw ? "Preview" : "Raw") {
                        showRaw.toggle()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Simple Markdown View

struct MarkdownView: View {
    let content: String
    
    var body: some View {
        let formatted = content
            .replacingOccurrences(of: #"\*\*(.+?)\*\*"#, with: "**$1**", options: .regularExpression)
        
        VStack(alignment: .leading, spacing: 0) {
            ForEach(parseMarkdown(content), id: \.self) { block in
                MarkdownBlockView(block: block)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    func parseMarkdown(_ text: String) -> [MarkdownBlock] {
        var blocks: [MarkdownBlock] = []
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        var currentParagraph: [String] = []
        
        func flushParagraph() {
            if !currentParagraph.isEmpty {
                blocks.append(.paragraph(currentParagraph.joined(separator: "\n")))
                currentParagraph = []
            }
        }
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            if trimmed.hasPrefix("### ") {
                flushParagraph()
                blocks.append(.heading3(String(trimmed.dropFirst(4))))
            } else if trimmed.hasPrefix("## ") {
                flushParagraph()
                blocks.append(.heading2(String(trimmed.dropFirst(3))))
            } else if trimmed.hasPrefix("# ") {
                flushParagraph()
                blocks.append(.heading1(String(trimmed.dropFirst(2))))
            } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
                flushParagraph()
                blocks.append(.bullet(String(trimmed.dropFirst(2))))
            } else if trimmed.hasPrefix("```") {
                flushParagraph()
                blocks.append(.codeBlock(String(trimmed.dropFirst(3))))
            } else if trimmed.isEmpty {
                flushParagraph()
            } else {
                currentParagraph.append(String(line))
            }
        }
        flushParagraph()
        return blocks
    }
}

enum MarkdownBlock: Hashable {
    case heading1(String)
    case heading2(String)
    case heading3(String)
    case paragraph(String)
    case bullet(String)
    case codeBlock(String)
}

struct MarkdownBlockView: View {
    let block: MarkdownBlock
    
    var body: some View {
        switch block {
        case .heading1(let text):
            Text(text)
                .font(.title2)
                .fontWeight(.bold)
                .padding(.top, 16)
                .padding(.bottom, 4)
        case .heading2(let text):
            Text(text)
                .font(.title3)
                .fontWeight(.semibold)
                .padding(.top, 12)
                .padding(.bottom, 4)
        case .heading3(let text):
            Text(text)
                .font(.headline)
                .padding(.top, 8)
                .padding(.bottom, 2)
        case .paragraph(let text):
            Text(attributedInlineMarkdown(text))
                .font(.body)
                .lineSpacing(4)
                .padding(.vertical, 2)
        case .bullet(let text):
            HStack(alignment: .top, spacing: 8) {
                Text("•")
                    .fontWeight(.bold)
                Text(attributedInlineMarkdown(text))
                    .font(.body)
            }
            .padding(.vertical, 2)
        case .codeBlock(let text):
            Text(text)
                .font(.system(.body, design: .monospaced))
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                .textSelection(.enabled)
                .padding(.vertical, 4)
        }
    }
    
    func attributedInlineMarkdown(_ text: String) -> String {
        // Simple inline markdown parsing
        var result = text
        // Bold: **text**
        result = result.replacingOccurrences(
            of: "\\*\\*(.+?)\\*\\*",
            with: "$1",
            options: .regularExpression
        )
        // Inline code: `text`
        result = result.replacingOccurrences(
            of: "`(.+?)`",
            with: "$1",
            options: .regularExpression
        )
        return result
    }
}

// MARK: - Terminal View

struct TerminalView: View {
    @EnvironmentObject var viewModel: TerminalViewModel
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Output area
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        Text(viewModel.output)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .id("bottom")
                    }
                    .padding()
                }
                .onChange(of: viewModel.output) {
                    withAnimation {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                }
            }
            .background(Color.black)
            .foregroundColor(.green)
            
            Divider()
            
            // Input area
            HStack {
                Text("$")
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.green)
                
                TextField("Enter command...", text: $viewModel.command)
                    .textFieldStyle(.plain)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.white)
                    .focused($isFocused)
                    .onSubmit {
                        Task {
                            await viewModel.execute(viewModel.command)
                            viewModel.command = ""
                        }
                    }
                
                Button {
                    Task {
                        await viewModel.execute(viewModel.command)
                        viewModel.command = ""
                    }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(viewModel.isLoading ? .gray : .green)
                }
                .disabled(viewModel.isLoading)
            }
            .padding()
            .background(Color(.systemGray6))
        }
        .background(Color.black)
        .navigationTitle("Terminal")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.clear()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
    }
}

// MARK: - Sessions View

struct SessionsView: View {
    @EnvironmentObject var viewModel: SessionViewModel
    @State private var selectedSession: SessionInfo?
    
    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.sessions.isEmpty {
                ProgressView("Loading sessions...")
            } else {
                List(viewModel.sessions) { session in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.filename)
                            .font(.headline)
                            .lineLimit(1)
                        HStack {
                            Text(session.modifiedDate, style: .date)
                            Text("·")
                            Text(session.modifiedDate, style: .time)
                            Spacer()
                            Text(session.sizeFormatted)
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedSession = session
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Sessions")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadSessions()
        }
        .sheet(item: $selectedSession) { session in
            SessionDetailView(session: session)
        }
    }
}

struct SessionDetailView: View {
    let session: SessionInfo
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("Session details for:")
                    .foregroundColor(.secondary)
                Text(session.filename)
                    .font(.headline)
                    .padding()
                Text("Size: \(session.sizeFormatted)")
                Text("Modified: \(session.modifiedDate.formatted())")
                Spacer()
            }
            .navigationTitle(session.filename)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @EnvironmentObject var settings: SettingsStore
    @Binding var showSetup: Bool
    @State private var testResult: String?
    @State private var isTesting = false
    
    var body: some View {
        Form {
            Section("Server") {
                TextField("Server URL", text: $settings.serverURL)
                    .autocorrectionDisabled()
                TextField("API Token", text: $settings.apiToken)
                    .autocorrectionDisabled()
                    .textContentType(.password)
            }
            
            Section {
                Button {
                    Task { await testConnection() }
                } label: {
                    HStack {
                        if isTesting {
                            ProgressView()
                        } else {
                            Image(systemName: "checkmark.circle")
                        }
                        Text("Test Connection")
                    }
                }
                .disabled(isTesting)
                
                if let result = testResult {
                    Text(result)
                        .font(.caption)
                        .foregroundColor(result.hasPrefix("OK") ? .green : .red)
                }
            }
            
            Section("Info") {
                LabeledContent("App", value: "HermesKB v1.0")
            }
        }
        .navigationTitle("Settings")
    }
    
    func testConnection() async {
        isTesting = true
        testResult = nil
        let api = KBAPIService(baseURL: settings.serverURL, token: settings.apiToken)
        do {
            let status = try await api.getStatus()
            testResult = "OK — Skills: \(status.skillsCount), Sessions: \(status.sessionsCount)"
        } catch {
            testResult = "Failed: \(error.localizedDescription)"
        }
        isTesting = false
    }
}

// MARK: - Preview

#Preview {
    let settings = SettingsStore()
    settings.serverURL = "http://localhost:8765"
    settings.apiToken = "test-token"
    ContentView()
        .environmentObject(settings)
}
