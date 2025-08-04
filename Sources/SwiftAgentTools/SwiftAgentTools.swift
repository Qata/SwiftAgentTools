#if DEBUG
import Foundation
import os.log

/// Main SwiftAgentTools class with Wormholy-style auto-initialization
public final class SwiftAgentTools {
    
    /// Auto-initialization using Wormholy pattern - runs immediately on module load
    internal static let autoInitializer: Void = {
        // Use Swift.print for initialization to avoid circular dependency
        Swift.print("🔥 SwiftAgentTools auto-initialization starting...")
        
        // 1. Auto-detect bundle ID
        Swift.print("🔍 Step 1: Auto-detecting bundle ID...")
        let bundleID = BundleDetector.detectBundleID()
        Swift.print("✅ Bundle ID detected: \(bundleID)")
        
        // 2. Auto-process command line arguments
        Swift.print("🔍 Step 2: Processing command line arguments...")
        let config = ArgumentProcessor.processArguments()
        Swift.print("✅ Arguments processed: debug=\(config.debugMode), verbose=\(config.verboseMode)")
        
        // 3. Configure logger with detected settings (must be before other components)
        Swift.print("🔍 Step 3: Configuring unified Logger...")
        Logger.configure(debugMode: config.debugMode, verboseMode: config.verboseMode)
        
        // 4. Auto-intercept print() statements
        Swift.print("🔍 Step 4: Enabling print interceptor...")
        PrintInterceptor.enable()
        
        // 5. Auto-monitor app lifecycle with timeout
        Swift.print("🔍 Step 5: Starting LifecycleMonitor...")
        LifecycleMonitor.start(timeout: config.timeout)
        
        Swift.print("✅ SwiftAgentTools auto-initialization complete!")
    }()
    
    /// Shared instance for manual access (optional)
    public static let shared = SwiftAgentTools()
    
    /// Private initializer
    private init() {
        // Force auto-initialization to run
        _ = SwiftAgentTools.autoInitializer
    }
    
    /// Manual configuration (optional - for advanced use cases)
    public static func configure(bundleID: String? = nil, 
                               debugMode: Bool? = nil,
                               verboseMode: Bool? = nil) {
        // Allow manual override if needed
        let finalBundleID = bundleID ?? BundleDetector.detectBundleID()
        let config = ArgumentProcessor.Configuration(
            debugMode: debugMode ?? ArgumentProcessor.detectDebugMode(),
            verboseMode: verboseMode ?? ArgumentProcessor.detectVerboseMode(),
            timeout: ArgumentProcessor.detectTimeout()
        )
        Logger.configure(debugMode: config.debugMode, verboseMode: config.verboseMode)
    }
}

#endif
