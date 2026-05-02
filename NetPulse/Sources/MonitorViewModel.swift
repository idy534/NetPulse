import SwiftUI
import Combine

/// ViewModel for the main monitor view
@MainActor
final class MonitorViewModel: ObservableObject {
    
    @Published var downloadSpeed: String = "0 B/s"
    @Published var uploadSpeed: String = "0 B/s"
    @Published var isMonitoring: Bool = false
    
    private var networkMonitor: NetworkMonitor?
    private var activityManager = ActivityManager()
    private var widgetReloadTimer: Timer?
    
    func startIfNeeded() {
        // Auto-start monitoring
        if !isMonitoring {
            start()
        }
    }
    
    func toggle() {
        if isMonitoring {
            stop()
        } else {
            start()
        }
    }
    
    private func start() {
        let monitor = NetworkMonitor(interval: 1.0) { [weak self] speed in
            Task { @MainActor in
                self?.updateSpeed(speed)
            }
        }
        
        networkMonitor = monitor
        monitor.start()
        isMonitoring = true
        
        // Start Live Activity
        activityManager.start()
        
        // Start periodic widget reload
        startWidgetReloadTimer()
    }
    
    private func stop() {
        networkMonitor?.stop()
        networkMonitor = nil
        isMonitoring = false
        
        // Stop Live Activity
        activityManager.stop()
        
        // Stop widget reload
        widgetReloadTimer?.invalidate()
        widgetReloadTimer = nil
        
        // Mark as stopped in shared data
        SharedSpeedData.markStopped()
    }
    
    private func updateSpeed(_ speed: SpeedReading) {
        downloadSpeed = speed.downloadFormatted
        uploadSpeed = speed.uploadFormatted
        
        // Save to shared storage for widgets
        SharedSpeedData.save(speed)
        
        // Update Live Activity
        activityManager.update(speed)
    }
    
    /// Periodically reload widget timelines to keep them fresh
    private func startWidgetReloadTimer() {
        widgetReloadTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
            // Import WidgetKit in the widget target, not here
            // WidgetCenter.shared.reloadAllTimelines() is called from widget code
            NotificationCenter.default.post(name: .init("ReloadWidgets"), object: nil)
        }
    }
}
