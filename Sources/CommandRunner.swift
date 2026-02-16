import Foundation

struct CommandRunner {
    @discardableResult
    static func run(_ command: String) -> String {
        if command.hasPrefix("applescript:") {
            let scriptSource = String(command.dropFirst("applescript:".count))
            return runAppleScript(scriptSource)
        }
        
        let task = Process()
        let pipe = Pipe()
        
        task.standardOutput = pipe
        task.standardError = pipe
        task.arguments = ["-c", command]
        task.launchPath = "/bin/zsh"
        task.standardInput = nil
        
        do {
            try task.run()
        } catch {
            return "Error launching command: \(error)"
        }
        
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8) ?? ""
    }
    
    static func runAppleScript(_ source: String) -> String {
        var error: NSDictionary?
        if let scriptObject = NSAppleScript(source: source) {
            let output = scriptObject.executeAndReturnError(&error)
            if let error = error {
                return "AppleScript Error: \(error)"
            }
            return output.stringValue ?? "" // Return value of the script
        }
        return "Failed to initialize NSAppleScript"
    }

    static func runAsync(_ command: String) {
        DispatchQueue.global(qos: .userInitiated).async {
            let output = run(command)
            log(output)
        }
    }
    
    static func log(_ message: String) {
        let logFile = URL(fileURLWithPath: "/tmp/toggle_debug.log")
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .medium)
        let logEntry = "[\(timestamp)] \(message)\n"
        
        if let handle = try? FileHandle(forWritingTo: logFile) {
            handle.seekToEndOfFile()
            handle.write(logEntry.data(using: .utf8)!)
            handle.closeFile()
        } else {
            try? logEntry.write(to: logFile, atomically: true, encoding: .utf8)
        }
    }
}
