import Foundation

/// Shared data layer for communication between app and widgets via App Group UserDefaults
struct SharedSpeedData {
    
    static let appGroupID = "group.com.netpulse.shared"
    static let keyDownloadBps = "downloadBps"
    static let keyUploadBps = "uploadBps"
    static let keyTimestamp = "lastUpdateTimestamp"
    static let keyIsActive = "isMonitoring"
    
    private static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }
    
    /// Save current speed data to shared storage
    static func save(_ speed: SpeedReading) {
        let defaults = sharedDefaults
        defaults?.set(speed.downloadBps, forKey: keyDownloadBps)
        defaults?.set(speed.uploadBps, forKey: keyUploadBps)
        defaults?.set(speed.timestamp, forKey: keyTimestamp)
        defaults?.set(true, forKey: keyIsActive)
        defaults?.synchronize()
    }
    
    /// Load the latest speed data from shared storage
    static func load() -> SpeedReading {
        let defaults = sharedDefaults
        return SpeedReading(
            downloadBps: defaults?.double(forKey: keyDownloadBps) ?? 0,
            uploadBps: defaults?.double(forKey: keyUploadBps) ?? 0,
            timestamp: defaults?.double(forKey: keyTimestamp) ?? 0
        )
    }
    
    /// Check if monitoring is active
    static var isActive: Bool {
        sharedDefaults?.bool(forKey: keyIsActive) ?? false
    }
    
    /// Mark monitoring as stopped
    static func markStopped() {
        sharedDefaults?.set(false, forKey: keyIsActive)
        sharedDefaults?.synchronize()
    }
}
