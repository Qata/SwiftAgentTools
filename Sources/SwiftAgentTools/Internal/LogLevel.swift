#if DEBUG
import Foundation

/// Log levels for development logging
public enum LogLevel: String, CaseIterable, Hashable {
    case debug = "DEBUG"
    case info = "INFO"
    case verbose = "VERBOSE" 
    case warning = "WARNING"
    case error = "ERROR"
    
    public var emoji: String {
        switch self {
        case .debug: return "•"
        case .info: return "ℹ"
        case .verbose: return "…"
        case .warning: return "!"
        case .error: return "✗"
        }
    }
}

#endif