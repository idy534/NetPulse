import Foundation
import ActivityKit

/// Manages the Live Activity for Dynamic Island
final class ActivityManager {
    
    private var currentActivity: Activity<NetPulseActivityAttributes>?
    
    /// Start a new Live Activity
    func start() {
        // Check if Live Activities are available
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("[ActivityManager] Live Activities not enabled")
            return
        }
        
        // End any existing activity
        if let existing = currentActivity {
            Task { await existing.end(nil, dismissalPolicy: .immediate) }
        }
        
        let attributes = NetPulseActivityAttributes()
        let initialState = NetPulseActivityAttributes.ContentState.initial
        
        do {
            let activity = try Activity<NetPulseActivityAttributes>.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil),
                pushType: nil
            )
            currentActivity = activity
            print("[ActivityManager] Live Activity started: \(activity.id)")
        } catch {
            print("[ActivityManager] Failed to start Live Activity: \(error)")
        }
    }
    
    /// Update the Live Activity with new speed data
    func update(_ speed: SpeedReading) {
        guard let activity = currentActivity else { return }
        
        let state = NetPulseActivityAttributes.ContentState(
            downloadSpeed: speed.downloadFormatted,
            uploadSpeed: speed.uploadFormatted,
            downloadBps: speed.downloadBps,
            uploadBps: speed.uploadBps
        )
        
        Task {
            await activity.update(
                .init(state: state, staleDate: Date().addingTimeInterval(60))
            )
        }
    }
    
    /// End the Live Activity
    func stop() {
        guard let activity = currentActivity else { return }
        Task {
            await activity.end(nil, dismissalPolicy: .after(.now))
            currentActivity = nil
        }
    }
    
    /// Check if there's an active Live Activity
    var isActive: Bool {
        currentActivity != nil
    }
}
