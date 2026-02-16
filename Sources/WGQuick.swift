import SwiftUI

@main
struct WGQuick: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {

        MenuBarExtra("WG Quick", systemImage: iconName) {
            // Status Header
            Text("WG Quick: \(statusText)")
                .font(.headline)
            
            Divider()
            
            // Detail Items
            if appState.status == .partial || appState.status == .connected {
                Text("Local: \(appState.localStatus ? "ON" : "OFF")")
                Text("Remote: \(appState.remoteStatus ? "ON" : "OFF")")
                Divider()
            }
            
            // Toggle Button
            Button(action: {
                appState.toggle()
            }) {
                Text(toggleButtonText)
            }
            .disabled(appState.status == .toggling)
            
            Divider()
            
            Button("Verify Status") {
                appState.verifyState()
            }
            
            Divider()
            
            // Quit Button
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
    }
    
    var iconName: String {
        switch appState.status {
        case .connected: return "bolt.fill"
        case .disconnected: return "bolt.slash" // or just bolt
        case .partial: return "exclamationmark.triangle"
        case .toggling: return "arrow.triangle.2.circlepath" // Spinning?
        case .unknown: return "questionmark.circle"
        }
    }
    
    var statusText: String {
        switch appState.status {
        case .connected: return "Connected"
        case .disconnected: return "Disconnected"
        case .partial: return "Partial Connection"
        case .toggling: return "Working..."
        case .unknown: return "Unknown"
        }
    }
    
    var toggleButtonText: String {
        switch appState.status {
        case .connected: return "Disconnect"
        case .disconnected: return "Connect"
        case .partial: return "Disconnect All" // Safe default
        case .toggling: return "Working..."
        case .unknown: return "Connect"
        }
    }
}
