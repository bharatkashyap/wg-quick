import Foundation
import SwiftUI

class AppState: ObservableObject {
    enum Status {
        case connected
        case disconnected
        case partial
        case unknown
        case toggling
    }
    
    @Published var status: Status = .unknown
    @Published var localStatus: Bool = false
    @Published var remoteStatus: Bool = false
    
    private func getEnv(_ key: String) -> String {
        return ProcessInfo.processInfo.environment[key] ?? ""
    }
    
    init() {
        EnvLoader.load()
        verifyState()
    }
    
    func toggle() {
        
        // Determine target state based on current status
        // If connected, go to OFF.
        // If disconnected, go to ON.
        // If partial (one on, one off), force OFF (Disconnect All) to reach a clean state.
        let targetIsOn = (status == .disconnected || status == .unknown)
        
        status = .toggling
        
        let localCommand = targetIsOn ? getEnv("WG_START_LOCAL") : getEnv("WG_STOP_LOCAL")
        let remoteCommand = targetIsOn ? getEnv("WG_START_REMOTE") : getEnv("WG_STOP_REMOTE")
        
        CommandRunner.log("Toggling to \(targetIsOn ? "ON" : "OFF")...")
        
        // Run commands concurrently
        let group = DispatchGroup()
        
        group.enter()
        DispatchQueue.global().async {
            let output = CommandRunner.run(localCommand)
            CommandRunner.log("Local Command Output: \(output)")
            group.leave()
        }
        
        group.enter()
        DispatchQueue.global().async {
            let output = CommandRunner.run(remoteCommand)
            CommandRunner.log("Remote Command Output: \(output)")
            group.leave()
        }
        
        group.notify(queue: .main) {
            // After commands finish, verify state
            self.verifyState()
        }
    }
    
    func verifyState() {
        let localCheck = getEnv("WG_CHECK_LOCAL")
        let remoteCheck = getEnv("WG_CHECK_REMOTE")
        
        guard !localCheck.isEmpty, !remoteCheck.isEmpty else { return }
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
    
            
            let localOutput = CommandRunner.run(localCheck)
            let remoteOutput = CommandRunner.run(remoteCheck)            
            
            // Check for "UP" flag in ifconfig/ip link output
            // Local: "flags=8051<UP,..."
            // Remote: "<...UP...>"
            let localOn = localOutput.contains("<UP") || localOutput.contains(",UP")
            let remoteOn = remoteOutput.contains("<UP") || remoteOutput.contains(",UP")
            
            CommandRunner.log("Verify Raw Local: '\(localOutput)' -> \(localOn)")
            CommandRunner.log("Verify Raw Remote: '\(remoteOutput)' -> \(remoteOn)")
            
            DispatchQueue.main.async {
                self?.localStatus = localOn
                self?.remoteStatus = remoteOn
                
                if localOn && remoteOn {
                    self?.status = .connected
                } else if !localOn && !remoteOn {
                    self?.status = .disconnected
                } else {
                    self?.status = .partial
                }
                
                CommandRunner.log("Status Updated: \(self?.status ?? .unknown)")
            }
        }
    }
    

}
