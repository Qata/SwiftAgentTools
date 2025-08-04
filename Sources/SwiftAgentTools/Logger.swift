#if DEBUG
import Foundation
import os.log
import os

public struct Logger {
  
  public static var enabledLevels: Set<LogLevel> = [.info, .warning, .error]
  public static var isEnabled: Bool = true
  
  // Unified logging system loggers - auto-detect bundle ID
  private static var subsystem: String {
    guard let bundleID = Bundle.main.bundleIdentifier, !bundleID.isEmpty else {
      fatalError("Logger: Unable to detect bundle ID. Bundle.main.bundleIdentifier is nil or empty. Unified logging cannot work without a valid bundle ID.")
    }
    Swift.print("🔍 Logger subsystem detected: \(bundleID)")
    return bundleID
  }
  private static var debugLogger: os.Logger {
    os.Logger(subsystem: subsystem, category: "debug")
  }
  private static var infoLogger: os.Logger {
    os.Logger(subsystem: subsystem, category: "info")
  }
  private static var verboseLogger: os.Logger {
    os.Logger(subsystem: subsystem, category: "verbose")
  }
  private static var warningLogger: os.Logger {
    os.Logger(subsystem: subsystem, category: "warning")
  }
  private static var errorLogger: os.Logger {
    os.Logger(subsystem: subsystem, category: "error")
  }
  
  /// Configure logger with command line arguments
  public static func configure(debugMode: Bool, verboseMode: Bool) {
    // Use Swift.print to avoid circular dependency during initialization
    Swift.print("🔧 Logger.configure called: debugMode=\(debugMode), verboseMode=\(verboseMode)")
    enabledLevels = [.info, .warning, .error] // Always include these
    
    if debugMode {
      enabledLevels.insert(.debug)
      Swift.print("✅ Debug logging enabled")
    }
    
    if verboseMode {
      enabledLevels.insert(.verbose)
      Swift.print("✅ Verbose logging enabled")
    }
    
    Swift.print("📋 Final enabled levels: \(enabledLevels)")
    isEnabled = true
  }
  
  /// Main logging function
  public static func log(
    _ level: LogLevel,
    _ message: @autoclosure () -> String,
    file: String? = #file,
    function: String? = #function,
    line: Int? = #line
  ) {
    // Force SwiftAgentTools auto-initialization (static let runs only once)
    _ = SwiftAgentTools.autoInitializer
    
    guard isEnabled && enabledLevels.contains(level) else { return }
    
    let logMessage: String
    if let file = file, let function = function, let line = line {
      let filename = URL(fileURLWithPath: file).lastPathComponent
      let location = "\(filename):\(line)"
      logMessage = "\(level.emoji) [\(location)] \(function) - \(message())"
    } else {
      logMessage = "\(message())"
    }
    
    switch level {
    case .debug:
      debugLogger.debug("\(logMessage)")
    case .info:
      infoLogger.info("\(logMessage)")
    case .verbose:
      verboseLogger.info("\(logMessage)")
    case .warning:
      warningLogger.warning("\(logMessage)")
    case .error:
      errorLogger.error("\(logMessage)")
    }
  }
  
  /// Debug level logging - development debugging, implementation details
  public static func debug(
    _ message: @autoclosure () -> String,
    file: String? = #file,
    function: String? = #function,
    line: Int? = #line
  ) {
    log(.debug, message(), file: file, function: function, line: line)
  }
  
  /// Info level logging - general informational messages
  public static func info(
    _ message: @autoclosure () -> String,
    file: String? = #file,
    function: String? = #function,
    line: Int? = #line
  ) {
    log(.info, message(), file: file, function: function, line: line)
  }
  
  /// Verbose level logging - high-frequency operational details, usually spam
  public static func verbose(
    _ message: @autoclosure () -> String,
    file: String? = #file,
    function: String? = #function,
    line: Int? = #line
  ) {
    log(.verbose, message(), file: file, function: function, line: line)
  }
  
  /// Warning level logging - important but non-critical issues
  public static func warning(
    _ message: @autoclosure () -> String,
    file: String? = #file,
    function: String? = #function,
    line: Int? = #line
  ) {
    log(.warning, message(), file: file, function: function, line: line)
  }
  
  /// Error level logging - critical issues
  public static func error(
    _ message: @autoclosure () -> String,
    file: String? = #file,
    function: String? = #function,
    line: Int? = #line
  ) {
    log(.error, message(), file: file, function: function, line: line)
  }
  
  /// Disable all logging
  public static func disable() {
    isEnabled = false
  }
  
  /// Enable logging with specified levels
  public static func enable(levels: Set<LogLevel> = [.info, .warning, .error]) {
    isEnabled = true
    enabledLevels = levels
  }
}

/// Global logging function with enum-based level selection
public func log(
  _ level: LogLevel,
  _ message: @autoclosure () -> String,
  file: String? = #file,
  function: String? = #function,
  line: Int? = #line
) {
  Logger.log(level, message(), file: file, function: function, line: line)
}

#endif
