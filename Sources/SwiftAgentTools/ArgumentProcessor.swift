#if DEBUG
import Foundation

/// Processes command line arguments automatically
internal struct ArgumentProcessor {
    
    /// Configuration extracted from arguments
    struct Configuration {
        let debugMode: Bool
        let verboseMode: Bool
        let timeout: TimeInterval?
        
        init(debugMode: Bool = false, 
             verboseMode: Bool = false, 
             timeout: TimeInterval? = nil) {
            self.debugMode = debugMode
            self.verboseMode = verboseMode
            self.timeout = timeout
        }
    }
    
    /// Auto-process command line arguments
    static func processArguments() -> Configuration {
        let arguments = ProcessInfo.processInfo.arguments
        
        return Configuration(
            debugMode: detectDebugMode(from: arguments),
            verboseMode: detectVerboseMode(from: arguments),
            timeout: detectTimeout(from: arguments)
        )
    }
    
    /// Detect debug mode from arguments
    static func detectDebugMode(from arguments: [String] = ProcessInfo.processInfo.arguments) -> Bool {
        return arguments.contains("-debug") || arguments.contains("-d")
    }
    
    /// Detect verbose mode from arguments
    static func detectVerboseMode(from arguments: [String] = ProcessInfo.processInfo.arguments) -> Bool {
        return arguments.contains("-verbose") || arguments.contains("-v")
    }
    
    /// Detect timeout from arguments
    static func detectTimeout(from arguments: [String] = ProcessInfo.processInfo.arguments) -> TimeInterval? {
        return arguments.first { $0.hasPrefix("-timeout=") }
            .flatMap { $0.split(separator: "=").last }
            .flatMap { TimeInterval($0) }
    }
    
    // Convenience methods for manual configuration
    static func detectDebugMode() -> Bool { detectDebugMode(from: ProcessInfo.processInfo.arguments) }
    static func detectVerboseMode() -> Bool { detectVerboseMode(from: ProcessInfo.processInfo.arguments) }
    static func detectTimeout() -> TimeInterval? { detectTimeout(from: ProcessInfo.processInfo.arguments) }
}

#endif