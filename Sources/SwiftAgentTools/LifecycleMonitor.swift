#if DEBUG
import Foundation
#if canImport(UIKit)
import UIKit
#endif
import Combine

/// LifecycleMonitor automatically tracks app lifecycle events and logs them
internal struct LifecycleMonitor {
  /// Tracking state to prevent duplicate initialization
  private static var isMonitoring = false
  
  /// Timeout configuration for automatic app termination
  private static var timeoutDuration: TimeInterval?
  
  /// Combine cancellables storage
  private static var cancellables = Set<AnyCancellable>()
  
  /// Timeout timer cancellable (separate to allow individual cancellation)
  private static var timeoutCancellable: AnyCancellable?
  
  /// Start automatic app lifecycle monitoring
  static func start(timeout: TimeInterval? = nil) {
    timeoutDuration = timeout
    guard !isMonitoring else { return }
    
    setupCombineMonitoring()
    
    isMonitoring = true
    Swift.print("🚀 LifecycleMonitor started - app state changes will be logged")
  }
  
  /// Set up Combine-based monitoring with unified publishers
  private static func setupCombineMonitoring() {
    // Publishers for different event types
    let activatedPublisher = activatedPublisher()
    let deactivatedPublisher = deactivatedPublisher() 
    let backgroundedPublisher = backgroundedPublisher()
    let foregroundedPublisher = foregroundedPublisher()
    let terminatedPublisher = terminatedPublisher()
    let memoryWarningPublisher = memoryWarningPublisher()
    
    // Set up activation monitoring with timeout
    activatedPublisher
      .receive(on: DispatchQueue.main)
      .sink { _ in
        Logger.debug("App/Scene became active (foreground + interactive)")
        
        if let timeout = timeoutDuration {
          timeoutCancellable = Timer.publish(every: timeout, on: .main, in: .common)
            .autoconnect()
            .first()
            .sink { _ in
              Logger.warning("Stopping log monitoring due to \(timeout)s timeout!")
            }
        }
      }
      .store(in: &cancellables)
    
    // Set up deactivation monitoring
    deactivatedPublisher
      .receive(on: DispatchQueue.main)
      .sink { _ in
        Logger.debug("App/Scene will deactivate (becoming inactive)")
      }
      .store(in: &cancellables)
    
    // Set up background monitoring - critical event
    backgroundedPublisher
      .receive(on: DispatchQueue.main)
      .sink { _ in
        Logger.warning("Stopping log monitoring due to backgrounding.")
        timeoutCancellable?.cancel()
      }
      .store(in: &cancellables)
    
    // Set up foreground monitoring
    foregroundedPublisher
      .receive(on: DispatchQueue.main)
      .sink { _ in
        Logger.debug("App/Scene will enter foreground (becoming visible)")
      }
      .store(in: &cancellables)
    
    // Set up termination monitoring
    terminatedPublisher
      .receive(on: DispatchQueue.main)
      .sink { _ in
        Logger.warning("App will terminate (process ending)")
      }
      .store(in: &cancellables)
    
    // Set up memory warning monitoring
    memoryWarningPublisher
      .receive(on: DispatchQueue.main)
      .sink { _ in
        Logger.warning("App received memory warning")
      }
      .store(in: &cancellables)
  }
  
  /// Unified publisher for activation events (Scene + App with deduplication)
  private static func activatedPublisher() -> AnyPublisher<Void, Never> {
#if canImport(UIKit)
    if #available(iOS 13.0, *) {
      let scenePublisher = NotificationCenter.default
        .publisher(for: UIScene.didActivateNotification)
        .map { _ in () }
      
      let appPublisher = NotificationCenter.default
        .publisher(for: UIApplication.didBecomeActiveNotification)
        .map { _ in () }
      
      return Publishers.Merge(scenePublisher, appPublisher)
        .debounce(for: .milliseconds(100), scheduler: DispatchQueue.main)
        .eraseToAnyPublisher()
    } else {
      return NotificationCenter.default
        .publisher(for: UIApplication.didBecomeActiveNotification)
        .map { _ in () }
        .eraseToAnyPublisher()
    }
#else
    return Empty().eraseToAnyPublisher()
#endif
  }
  
  /// Unified publisher for deactivation events
  private static func deactivatedPublisher() -> AnyPublisher<Void, Never> {
#if canImport(UIKit)
    if #available(iOS 13.0, *) {
      let scenePublisher = NotificationCenter.default
        .publisher(for: UIScene.willDeactivateNotification)
        .map { _ in () }
      
      let appPublisher = NotificationCenter.default
        .publisher(for: UIApplication.willResignActiveNotification)
        .map { _ in () }
      
      return Publishers.Merge(scenePublisher, appPublisher)
        .debounce(for: .milliseconds(100), scheduler: DispatchQueue.main)
        .eraseToAnyPublisher()
    } else {
      return NotificationCenter.default
        .publisher(for: UIApplication.willResignActiveNotification)
        .map { _ in () }
        .eraseToAnyPublisher()
    }
#else
    return Empty().eraseToAnyPublisher()
#endif
  }
  
  /// Unified publisher for background events
  private static func backgroundedPublisher() -> AnyPublisher<Void, Never> {
#if canImport(UIKit)
    if #available(iOS 13.0, *) {
      let scenePublisher = NotificationCenter.default
        .publisher(for: UIScene.didEnterBackgroundNotification)
        .map { _ in () }
      
      let appPublisher = NotificationCenter.default
        .publisher(for: UIApplication.didEnterBackgroundNotification)
        .map { _ in () }
      
      return Publishers.Merge(scenePublisher, appPublisher)
        .debounce(for: .milliseconds(100), scheduler: DispatchQueue.main)
        .eraseToAnyPublisher()
    } else {
      return NotificationCenter.default
        .publisher(for: UIApplication.didEnterBackgroundNotification)
        .map { _ in () }
        .eraseToAnyPublisher()
    }
#else
    return Empty().eraseToAnyPublisher()
#endif
  }
  
  /// Unified publisher for foreground events
  private static func foregroundedPublisher() -> AnyPublisher<Void, Never> {
#if canImport(UIKit)
    if #available(iOS 13.0, *) {
      let scenePublisher = NotificationCenter.default
        .publisher(for: UIScene.willEnterForegroundNotification)
        .map { _ in () }
      
      let appPublisher = NotificationCenter.default
        .publisher(for: UIApplication.willEnterForegroundNotification)
        .map { _ in () }
      
      return Publishers.Merge(scenePublisher, appPublisher)
        .debounce(for: .milliseconds(100), scheduler: DispatchQueue.main)
        .eraseToAnyPublisher()
    } else {
      return NotificationCenter.default
        .publisher(for: UIApplication.willEnterForegroundNotification)
        .map { _ in () }
        .eraseToAnyPublisher()
    }
#else
    return Empty().eraseToAnyPublisher()
#endif
  }
  
  /// Publisher for app termination events
  private static func terminatedPublisher() -> AnyPublisher<Void, Never> {
#if canImport(UIKit)
    return NotificationCenter.default
      .publisher(for: UIApplication.willTerminateNotification)
      .map { _ in () }
      .eraseToAnyPublisher()
#else
    return Empty().eraseToAnyPublisher()
#endif
  }
  
  /// Publisher for memory warning events
  private static func memoryWarningPublisher() -> AnyPublisher<Void, Never> {
#if canImport(UIKit)
    return NotificationCenter.default
      .publisher(for: UIApplication.didReceiveMemoryWarningNotification)
      .map { _ in () }
      .eraseToAnyPublisher()
#else
    return Empty().eraseToAnyPublisher()
#endif
  }
  
  /// Stop lifecycle monitoring and clean up Combine subscriptions
  static func stop() {
    guard isMonitoring else { return }
    
    // Cancel timeout timer if active
    timeoutCancellable?.cancel()
    timeoutCancellable = nil
    
    // Cancel all Combine subscriptions
    cancellables.removeAll()
    
    isMonitoring = false
    Logger.debug("LifecycleMonitor stopped")
  }
}

#endif
