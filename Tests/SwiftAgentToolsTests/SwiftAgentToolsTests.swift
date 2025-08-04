import XCTest
@testable import SwiftAgentTools

final class SwiftAgentToolsTests: XCTestCase {
  
  func testBundleDetection() {
    let bundleID = BundleDetector.detectBundleID()
    XCTAssertFalse(bundleID.isEmpty, "Bundle ID should not be empty")
    XCTAssertTrue(BundleDetector.isValidBundleID(bundleID), "Bundle ID should be valid format")
    XCTAssertTrue(bundleID.contains("."), "Bundle ID should contain dots")
  }
  
  func testArgumentProcessing() {
    // Test debug flag detection
    XCTAssertTrue(ArgumentProcessor.detectDebugMode(from: ["-debug"]), "Should detect -debug flag")
    XCTAssertTrue(ArgumentProcessor.detectDebugMode(from: ["-d"]), "Should detect -d flag")
    XCTAssertFalse(ArgumentProcessor.detectDebugMode(from: []), "Should not detect debug without flags")
    
    // Test verbose flag detection
    XCTAssertTrue(ArgumentProcessor.detectVerboseMode(from: ["-verbose"]), "Should detect -verbose flag")
    XCTAssertTrue(ArgumentProcessor.detectVerboseMode(from: ["-v"]), "Should detect -v flag")
    XCTAssertFalse(ArgumentProcessor.detectVerboseMode(from: []), "Should not detect verbose without flags")
    
    // Test timeout detection
    XCTAssertEqual(ArgumentProcessor.detectTimeout(from: ["-timeout=30"]), 30.0, "Should parse timeout value")
    XCTAssertEqual(ArgumentProcessor.detectTimeout(from: ["-timeout=120"]), 120.0, "Should parse different timeout value")
    XCTAssertNil(ArgumentProcessor.detectTimeout(from: []), "Should return nil without timeout flag")
    XCTAssertNil(ArgumentProcessor.detectTimeout(from: ["-timeout=invalid"]), "Should return nil for invalid timeout")
  }
  
  func testArgumentConfiguration() {
    let config1 = ArgumentProcessor.Configuration(debugMode: true, verboseMode: false, timeout: 30.0)
    XCTAssertTrue(config1.debugMode)
    XCTAssertFalse(config1.verboseMode)
    XCTAssertEqual(config1.timeout, 30.0)
    
    let config2 = ArgumentProcessor.Configuration()
    XCTAssertFalse(config2.debugMode)
    XCTAssertFalse(config2.verboseMode)
    XCTAssertNil(config2.timeout)
  }
  
  func testLoggerConfiguration() {
    let config = ArgumentProcessor.Configuration(debugMode: true, verboseMode: false, timeout: nil)
    Logger.configure(debugMode: true, verboseMode: false)
    
    XCTAssertTrue(Logger.enabledLevels.contains(.debug), "Debug level should be enabled")
    XCTAssertTrue(Logger.enabledLevels.contains(.warning), "Warning level should always be enabled")
    XCTAssertTrue(Logger.enabledLevels.contains(.error), "Error level should always be enabled")
    XCTAssertFalse(Logger.enabledLevels.contains(.verbose), "Verbose level should not be enabled")
    XCTAssertTrue(Logger.isEnabled, "Logger should be enabled")
  }
  
  func testLoggerVerboseMode() {
    let config = ArgumentProcessor.Configuration(debugMode: false, verboseMode: true, timeout: nil)
    Logger.configure(debugMode: false, verboseMode: true)
    
    XCTAssertFalse(Logger.enabledLevels.contains(.debug), "Debug level should not be enabled")
    XCTAssertTrue(Logger.enabledLevels.contains(.verbose), "Verbose level should be enabled")
    XCTAssertTrue(Logger.enabledLevels.contains(.warning), "Warning level should always be enabled")
    XCTAssertTrue(Logger.enabledLevels.contains(.error), "Error level should always be enabled")
  }
  
  func testAutoInitialization() {
    // Test that SwiftAgentTools.shared is accessible and configured
    let instance = SwiftAgentTools.shared
    XCTAssertNotNil(instance, "SwiftAgentTools shared instance should exist")
    
    // Auto-initialization should have occurred when module was imported
    // This is tested implicitly by the fact that other tests can use Logger
  }
  
  func testLogLevelProperties() {
    XCTAssertEqual(LogLevel.debug.rawValue, "DEBUG")
    XCTAssertEqual(LogLevel.verbose.rawValue, "VERBOSE")
    XCTAssertEqual(LogLevel.warning.rawValue, "WARNING")
    XCTAssertEqual(LogLevel.error.rawValue, "ERROR")
    
    XCTAssertEqual(LogLevel.debug.emoji, "•")
    XCTAssertEqual(LogLevel.verbose.emoji, "…")
    XCTAssertEqual(LogLevel.warning.emoji, "!")
    XCTAssertEqual(LogLevel.error.emoji, "✗")
  }
  
  func testBundleIDValidation() {
    XCTAssertTrue(BundleDetector.isValidBundleID("com.example.app"))
    XCTAssertTrue(BundleDetector.isValidBundleID("org.test.MyApp"))
    XCTAssertTrue(BundleDetector.isValidBundleID("io.github.project.name"))
    
    XCTAssertFalse(BundleDetector.isValidBundleID(""))
    XCTAssertFalse(BundleDetector.isValidBundleID("app"))
    XCTAssertFalse(BundleDetector.isValidBundleID(".com.example"))
    XCTAssertFalse(BundleDetector.isValidBundleID("com.example."))
    XCTAssertFalse(BundleDetector.isValidBundleID("ab"))
  }
}
