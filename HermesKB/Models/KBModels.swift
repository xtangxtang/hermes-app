import Foundation

// MARK: - KB Models

struct FileNode: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let path: String
    let type: String // "file" or "directory"
    let children: [FileNode]?
    let size: Int?
    
    var isDirectory: Bool { type == "directory" }
    var isFile: Bool { type == "file" }
    
    init(name: String, path: String, type: String, children: [FileNode]? = nil, size: Int? = nil) {
        self.id = path
        self.name = name
        self.path = path
        self.type = type
        self.children = children
        self.size = size
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        path = try container.decode(String.self, forKey: .path)
        type = try container.decode(String.self, forKey: .type)
        children = try container.decodeIfPresent([FileNode].self, forKey: .children)
        size = try container.decodeIfPresent(Int.self, forKey: .size)
        id = path
    }
}

struct KBFile: Codable, Identifiable {
    let id = UUID()
    let path: String
    let name: String
    let content: String
    let frontmatter: [String: AnyCodable]?
    let size: Int
    
    var description: String? {
        frontmatter?["description"]?.value as? String
    }
    
    var tags: [String] {
        guard let tags = frontmatter?["tags"]?.value as? [String] else { return [] }
        return tags
    }
}

struct SearchResult: Codable, Identifiable {
    let id = UUID()
    let path: String
    let name: String
    let type: String
    let snippet: String?
}

struct SessionInfo: Codable, Identifiable {
    let id = UUID()
    let filename: String
    let path: String
    let size: Int
    let modified: TimeInterval
    
    var modifiedDate: Date {
        Date(timeIntervalSince1970: modified)
    }
    
    var sizeFormatted: String {
        if size > 1_000_000 {
            return String(format: "%.1f MB", Double(size) / 1_000_000)
        } else if size > 1_000 {
            return String(format: "%.1f KB", Double(size) / 1_000)
        }
        return "\(size) B"
    }
}

struct TerminalResponse: Codable {
    let output: String
    let exitCode: Int
    let error: String?
}

struct KBStatus: Codable {
    let hermesDir: String
    let skillsCount: Int
    let sessionsCount: Int
    let memoriesCount: Int
}

// MARK: - AnyCodable wrapper for YAML frontmatter

struct AnyCodable: Codable {
    let value: Any
    
    init(_ value: Any) {
        self.value = value
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let string = try? container.decode(String.self) {
            value = string
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map(\.value)
        } else if let dict = try? container.decode([String: AnyCodable].self) {
            value = dict.mapValues(\.value)
        } else {
            value = NSNull()
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch value {
        case let bool as Bool: try container.encode(bool)
        case let int as Int: try container.encode(int)
        case let double as Double: try container.encode(double)
        case let string as String: try container.encode(string)
        case let array as [Any]: try container.encode(array.map { AnyCodable($0) })
        case let dict as [String: Any]: try container.encode(dict.mapValues { AnyCodable($0) })
        default: try container.encodeNil()
        }
    }
}
