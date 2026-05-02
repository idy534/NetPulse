import SwiftUI
import WidgetKit

@main
struct NetPulseApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            MonitorView()
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        // Listen for widget reload notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reloadWidgets),
            name: .init("ReloadWidgets"),
            object: nil
        )
        return true
    }
    
    @objc private func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        // Request background time to keep monitoring
        var bgTaskID: UIBackgroundTaskIdentifier = .invalid
        bgTaskID = application.beginBackgroundTask(withName: "NetPulseMonitor") {
            application.endBackgroundTask(bgTaskID)
            bgTaskID = .invalid
        }
    }
}
