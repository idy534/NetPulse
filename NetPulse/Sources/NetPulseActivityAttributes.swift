import ActivityKit
import Foundation

/// Activity attributes for Dynamic Island / Live Activity
struct NetPulseActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var downloadSpeed: String
        var uploadSpeed: String
        var downloadBps: Double
        var uploadBps: Double
        
        static var initial: ContentState {
            ContentState(downloadSpeed: "0 B/s", uploadSpeed: "0 B/s", downloadBps: 0, uploadBps: 0)
        }
    }
    
    // Fixed attributes (set once when activity starts)
    var appName: String = "NetPulse"
}
