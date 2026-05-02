import Foundation

/// Raw byte counters from a single network interface reading
struct InterfaceSnapshot: Codable {
    let bytesIn: UInt64
    let bytesOut: UInt64
    let timestamp: TimeInterval
    
    static var empty: InterfaceSnapshot {
        InterfaceSnapshot(bytesIn: 0, bytesOut: 0, timestamp: 0)
    }
}

/// Calculated speed in bytes per second
struct SpeedReading: Codable {
    let downloadBps: Double  // bytes per second
    let uploadBps: Double    // bytes per second
    let timestamp: TimeInterval
    
    var downloadFormatted: String {
        SpeedReading.formatSpeed(downloadBps)
    }
    
    var uploadFormatted: String {
        SpeedReading.formatSpeed(uploadBps)
    }
    
    static func formatSpeed(_ bps: Double) -> String {
        if bps < 0 { return "0 B/s" }
        
        let absBps = abs(bps)
        switch absBps {
        case 0..<1024:
            return String(format: "%.0f B/s", absBps)
        case 1024..<(1024 * 1024):
            return String(format: "%.1f KB/s", absBps / 1024)
        case (1024 * 1024)..<(1024 * 1024 * 1024):
            return String(format: "%.2f MB/s", absBps / (1024 * 1024))
        default:
            return String(format: "%.2f GB/s", absBps / (1024 * 1024 * 1024))
        }
    }
    
    static var zero: SpeedReading {
        SpeedReading(downloadBps: 0, uploadBps: 0, timestamp: Date().timeIntervalSince1970)
    }
}

/// Calculates speed from two interface snapshots
struct SpeedCalculator {
    /// Calculate speed between two snapshots
    static func calculate(from previous: InterfaceSnapshot, to current: InterfaceSnapshot) -> SpeedReading {
        let timeDelta = current.timestamp - previous.timestamp
        guard timeDelta > 0 else { return .zero }
        
        let downloadDelta: Double
        if current.bytesIn >= previous.bytesIn {
            downloadDelta = Double(current.bytesIn - previous.bytesIn)
        } else {
            // Counter wrapped or interface reset
            downloadDelta = Double(current.bytesIn)
        }
        
        let uploadDelta: Double
        if current.bytesOut >= previous.bytesOut {
            uploadDelta = Double(current.bytesOut - previous.bytesOut)
        } else {
            uploadDelta = Double(current.bytesOut)
        }
        
        return SpeedReading(
            downloadBps: downloadDelta / timeDelta,
            uploadBps: uploadDelta / timeDelta,
            timestamp: current.timestamp
        )
    }
}
