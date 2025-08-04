#if DEBUG
import Foundation

/// Utility for detecting bundle ID automatically
internal struct BundleDetector {
    
    /// Auto-detect bundle ID from main bundle
    static func detectBundleID() -> String {
        // Primary: Bundle.main.bundleIdentifier
        if let bundleID = Bundle.main.bundleIdentifier, !bundleID.isEmpty {
            return bundleID
        }
        
        // Fallback: Bundle.main.infoDictionary
        if let bundleID = Bundle.main.infoDictionary?["CFBundleIdentifier"] as? String,
           !bundleID.isEmpty {
            return bundleID
        }
        
        // Critical error: Bundle ID is required for unified logging system
        fatalError("SwiftAgentTools: Unable to detect bundle ID. Bundle.main.bundleIdentifier is nil or empty. Unified logging cannot work without a valid bundle ID.")
    }
    
    /// Validate bundle ID format
    static func isValidBundleID(_ bundleID: String) -> Bool {
        // Basic validation: contains dots, reasonable length
        return bundleID.contains(".") && 
               bundleID.count > 3 && 
               bundleID.count < 200 &&
               !bundleID.hasPrefix(".") &&
               !bundleID.hasSuffix(".")
    }
}

#endif