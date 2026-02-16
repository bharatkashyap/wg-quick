
import Foundation

struct EnvLoader {
    static func load() {
        let fileManager = FileManager.default
        let currentPath = fileManager.currentDirectoryPath
        let envPath = URL(fileURLWithPath: currentPath).appendingPathComponent(".env")
        
        guard let content = try? String(contentsOf: envPath, encoding: .utf8) else {
            return
        }
        
        content.components(separatedBy: .newlines).forEach { line in
            let parts = line.split(separator: "=", maxSplits: 1).map { String($0) }
            if parts.count == 2 {
                let key = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
                var value = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
                
                // Remove surrounding quotes if present
                if (value.hasPrefix("\"") && value.hasSuffix("\"")) ||
                   (value.hasPrefix("'") && value.hasSuffix("'")) {
                    value = String(value.dropFirst().dropLast())
                }
                
                setenv(key, value, 1)
            }
        }
    }
}
