import Foundation
import Network
import Darwin

/// Monitors network traffic by polling system interface statistics
final class NetworkMonitor {
    
    private var previousSnapshot: InterfaceSnapshot?
    private var timer: DispatchSourceTimer?
    private let queue = DispatchQueue(label: "com.netpulse.monitor", qos: .userInitiated)
    private(set) var currentSpeed: SpeedReading = .zero
    private let onUpdate: (SpeedReading) -> Void
    
    /// Polling interval in seconds
    let interval: TimeInterval
    
    init(interval: TimeInterval = 1.0, onUpdate: @escaping (SpeedReading) -> Void) {
        self.interval = interval
        self.onUpdate = onUpdate
    }
    
    func start() {
        guard timer == nil else { return }
        
        // Initial snapshot
        previousSnapshot = readInterfaceBytes()
        
        let timerSource = DispatchSource.makeTimerSource(queue: queue)
        timerSource.schedule(deadline: .now() + interval, repeating: interval)
        timerSource.setEventHandler { [weak self] in
            self?.poll()
        }
        timerSource.resume()
        timer = timerSource
    }
    
    func stop() {
        timer?.cancel()
        timer = nil
        previousSnapshot = nil
    }
    
    private func poll() {
        let current = readInterfaceBytes()
        guard let previous = previousSnapshot else {
            previousSnapshot = current
            return
        }
        
        let speed = SpeedCalculator.calculate(from: previous, to: current)
        currentSpeed = speed
        previousSnapshot = current
        
        DispatchQueue.main.async { [weak self] in
            self?.onUpdate(speed)
        }
    }
    
    /// Read total bytes in/out from all non-loopback network interfaces
    private func readInterfaceBytes() -> InterfaceSnapshot {
        var totalIn: UInt64 = 0
        var totalOut: UInt64 = 0
        
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else {
            return InterfaceSnapshot(bytesIn: 0, bytesOut: 0, timestamp: Date().timeIntervalSince1970)
        }
        
        defer { freeifaddrs(ifaddr) }
        
        var ptr: UnsafeMutablePointer<ifaddrs>? = firstAddr
        while let addr = ptr?.pointee {
            let name = String(cString: addr.ifa_name)
            
            // Skip loopback and non-running interfaces
            let flags = addr.ifa_flags
            let isUp = (flags & UInt32(IFF_UP)) != 0
            let isRunning = (flags & UInt32(IFF_RUNNING)) != 0
            let isLoopback = (flags & UInt32(IFF_LOOPBACK)) != 0
            
            if isUp && isRunning && !isLoopback && name != "lo0" && name != "lo" {
                if let data = addr.ifa_data?.assumingMemoryBound(to: if_data.self).pointee {
                    totalIn += UInt64(data.ifi_ibytes)
                    totalOut += UInt64(data.ifi_obytes)
                }
            }
            
            ptr = addr.ifa_next
        }
        
        return InterfaceSnapshot(
            bytesIn: totalIn,
            bytesOut: totalOut,
            timestamp: Date().timeIntervalSince1970
        )
    }
}
