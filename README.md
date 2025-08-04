# SwiftAgentTools

Zero-configuration iOS development companion package for enhanced debugging and monitoring workflows.

## Features

- ✅ **Zero Configuration**: Just import and use - everything works automatically
- ✅ **Auto Bundle ID Detection**: Perfect coordination with monitoring scripts  
- ✅ **Command Line Arguments**: Automatic `-debug`/`-verbose`/`-timeout` processing
- ✅ **Unified Logging**: Compatible with `monitor-logs.sh` development scripts
- ✅ **LabBuddy Compatible**: Drop-in replacement API for existing LabBuddy Logger
- ✅ **DEBUG builds only**: Zero overhead in release builds via conditional compilation

## Installation

Add to your project via Swift Package Manager:

### Xcode
1. File → Add Package Dependencies
2. Enter: `https://github.com/your-org/SwiftAgentTools.git`
3. Select version and add to target

### Package.swift
```swift
dependencies: [
    .package(url: "https://github.com/your-org/SwiftAgentTools.git", from: "1.0.0")
]
```

## Usage

### Zero-Config Integration
```swift
// The entire integration:
import SwiftAgentTools

// Everything now works automatically:
DevelopmentLogger.debug("This appears in monitor-logs.sh!")
DevelopmentLogger.warning("Auto-detected bundle ID coordination")

// Command line arguments are automatically processed:
// -debug or -d enables debug logging
// -verbose or -v enables verbose logging  
// -timeout=30 sets timeout value
```

### API Compatibility
```swift
// LabBuddy migration - same API:
Logger.debug("Existing code works unchanged")
Logger.warning("Drop-in replacement")

// Or use DevelopmentLogger directly:
DevelopmentLogger.debug("New code")
DevelopmentLogger.verbose("Detailed info")
DevelopmentLogger.warning("Important notice")
DevelopmentLogger.error("Critical issue")
```

### Advanced Configuration (Optional)
```swift
// Manual configuration (rarely needed):
SwiftAgentTools.configure(
    bundleID: "com.custom.app",
    debugMode: true,
    verboseMode: false
)
```

## How It Works

### Auto-Initialization
When you import SwiftAgentTools, it automatically:

1. **Detects Bundle ID** from `Bundle.main.bundleIdentifier`
2. **Processes Command Line Arguments** for debug flags and timeout
3. **Configures Unified Logging** with the detected bundle ID
4. **Sets Up Log Levels** based on detected arguments

### Bundle ID Coordination
The auto-detected bundle ID perfectly coordinates with monitoring scripts:

```bash
# monitor-logs.sh uses the same bundle ID
--predicate "subsystem == \"$DETECTED_BUNDLE_ID\""
```

### Command Line Integration
Automatically processes these arguments:
- `-debug` or `-d`: Enables debug-level logging
- `-verbose` or `-v`: Enables verbose-level logging  
- `-timeout=30`: Sets timeout value (forwarded to app)

## Development Workflow Integration

### With Generic iOS Makefile
```bash
# These commands automatically pass arguments to your app:
make run                                    # Basic app launch
make run-with-args ARGS='-debug'          # Debug logging enabled
make run-with-args ARGS='-verbose -timeout=60'  # Verbose + timeout
```

### Log Monitoring
All SwiftAgentTools logging automatically appears in:
- Xcode console
- `monitor-logs.sh` scripts (via unified logging system)
- System Console.app (filtered by bundle ID)

## Requirements

- iOS 14.0+ / macOS 11.0+ / tvOS 14.0+ / watchOS 7.0+
- Swift 5.9+
- DEBUG builds only (automatically disabled in release)

## Phase 1 Features

This is Phase 1 of SwiftAgentTools with core functionality:

✅ **Implemented:**
- Auto-initialization system
- Bundle ID auto-detection  
- Command line argument processing
- DevelopmentLogger with unified logging
- LabBuddy API compatibility

🔄 **Coming in Phase 2:**
- Automatic `print()` interception
- SwiftUI view modifiers
- App lifecycle monitoring
- Enhanced development features

## Examples

### Basic Usage
```swift
import SwiftAgentTools

class MyViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Logging works immediately after import
        DevelopmentLogger.debug("View loaded - auto-detected bundle ID coordination")
        
        // Same API as LabBuddy Logger
        Logger.warning("Migration-friendly API")
    }
}
```

### SwiftUI Usage  
```swift
import SwiftAgentTools
import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Zero config - just use it
                    DevelopmentLogger.debug("SwiftUI app started")
                }
        }
    }
}
```

## Contributing

This package is part of the Generic iOS Makefile ecosystem. For issues and contributions, please see the main project repository.

## License

MIT License - see LICENSE file for details.