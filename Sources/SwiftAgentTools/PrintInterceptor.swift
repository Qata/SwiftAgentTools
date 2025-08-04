#if DEBUG
import Foundation

/// Custom print function that shadows Swift.print to route output to unified logging
/// This only affects code that imports SwiftAgentTools and uses unqualified print() calls
public func print(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    // Convert items to message string
    let message = items.map { "\($0)" }.joined(separator: separator)
    
    // Route to DevelopmentLogger instead of Swift.print
    // This ensures print() statements appear in monitor-logs.sh
    Logger.debug("[PRINT] \(message)")
}

/// PrintInterceptor handles automatic print() statement interception
internal struct PrintInterceptor {
    /// Enable automatic print() interception
    /// Note: The custom print() function above is automatically active when SwiftAgentTools is imported
    static func enable() {
        // The function override is automatic - this is just a marker for initialization
        // Use Swift.print to avoid using our own intercepted print() function
        Swift.print("PrintInterceptor enabled - print() calls will route to unified logging")
        Swift.print("Limitation: Only affects code that imports SwiftAgentTools and uses unqualified print()")
    }
}

#endif
