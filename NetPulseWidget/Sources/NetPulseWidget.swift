import WidgetKit
import SwiftUI

// MARK: - Widget Timeline Provider

struct SpeedTimelineProvider: TimelineProvider {
    
    typealias Entry = SpeedEntry
    
    func placeholder(in context: Context) -> SpeedEntry {
        SpeedEntry(
            date: Date(),
            downloadSpeed: "1.25 MB/s",
            uploadSpeed: "320 KB/s",
            isActive: true
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (SpeedEntry) -> Void) {
        let data = SharedSpeedData.load()
        let entry = SpeedEntry(
            date: Date(),
            downloadSpeed: data.downloadFormatted,
            uploadSpeed: data.uploadFormatted,
            isActive: SharedSpeedData.isActive
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<SpeedEntry>) -> Void) {
        let data = SharedSpeedData.load()
        let entry = SpeedEntry(
            date: Date(),
            downloadSpeed: data.downloadFormatted,
            uploadSpeed: data.uploadFormatted,
            isActive: SharedSpeedData.isActive
        )
        
        // Refresh every 5 seconds for near real-time updates
        let nextUpdate = Calendar.current.date(byAdding: .second, value: 5, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Timeline Entry

struct SpeedEntry: TimelineEntry {
    let date: Date
    let downloadSpeed: String
    let uploadSpeed: String
    let isActive: Bool
}

// MARK: - Widget Views

struct NetPulseWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: SpeedEntry
    
    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        case .systemLarge:
            largeView
        case .accessoryCircular:
            circularAccessory
        case .accessoryRectangular:
            rectangularAccessory
        case .accessoryInline:
            inlineAccessory
        @unknown default:
            smallView
        }
    }
    
    // MARK: - Small Widget
    private var smallView: some View {
        ZStack {
            Color.black
            
            VStack(spacing: 12) {
                // Header
                HStack {
                    Circle()
                        .fill(entry.isActive ? Color.green : Color.red)
                        .frame(width: 6, height: 6)
                    Text("NET//PULSE")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(.green.opacity(0.6))
                    Spacer()
                }
                
                // Download
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.cyan)
                        Text("DL")
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundColor(.cyan.opacity(0.6))
                    }
                    Text(entry.downloadSpeed)
                        .font(.system(size: 18, weight: .medium, design: .monospaced))
                        .foregroundColor(.cyan)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Upload
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.green)
                        Text("UL")
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundColor(.green.opacity(0.6))
                    }
                    Text(entry.uploadSpeed)
                        .font(.system(size: 18, weight: .medium, design: .monospaced))
                        .foregroundColor(.green)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
        }
    }
    
    // MARK: - Medium Widget
    private var mediumView: some View {
        ZStack {
            Color.black
            
            HStack(spacing: 20) {
                // Left: Brand
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(entry.isActive ? Color.green : Color.red)
                            .frame(width: 8, height: 8)
                            .shadow(color: entry.isActive ? .green : .red, radius: 3)
                        Text("NET//PULSE")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(.green.opacity(0.6))
                    }
                    Text(entry.isActive ? "MONITORING" : "STOPPED")
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundColor(entry.isActive ? .green.opacity(0.4) : .red.opacity(0.4))
                }
                
                Spacer()
                
                // Download
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Text("DOWNLOAD")
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundColor(.cyan.opacity(0.5))
                        Image(systemName: "arrow.down")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.cyan)
                    }
                    Text(entry.downloadSpeed)
                        .font(.system(size: 24, weight: .medium, design: .monospaced))
                        .foregroundColor(.cyan)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                
                // Upload
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Text("UPLOAD")
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundColor(.green.opacity(0.5))
                        Image(systemName: "arrow.up")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.green)
                    }
                    Text(entry.uploadSpeed)
                        .font(.system(size: 24, weight: .medium, design: .monospaced))
                        .foregroundColor(.green)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .padding(16)
        }
    }
    
    // MARK: - Large Widget
    private var largeView: some View {
        ZStack {
            Color.black
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(entry.isActive ? Color.green : Color.red)
                            .frame(width: 10, height: 10)
                            .shadow(color: entry.isActive ? .green : .red, radius: 4)
                        Text("NET//PULSE")
                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                            .foregroundColor(.green.opacity(0.6))
                    }
                    Spacer()
                    Text(entry.isActive ? "● LIVE" : "○ STOPPED")
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundColor(entry.isActive ? .green : .red)
                }
                
                Divider().background(Color.green.opacity(0.2))
                
                // Download
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.down.circle.fill")
                            .foregroundColor(.cyan)
                        Text("DOWNLOAD")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.cyan.opacity(0.6))
                    }
                    Text(entry.downloadSpeed)
                        .font(.system(size: 38, weight: .light, design: .monospaced))
                        .foregroundColor(.cyan)
                        .shadow(color: .cyan.opacity(0.3), radius: 6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Upload
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundColor(.green)
                        Text("UPLOAD")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.green.opacity(0.6))
                    }
                    Text(entry.uploadSpeed)
                        .font(.system(size: 38, weight: .light, design: .monospaced))
                        .foregroundColor(.green)
                        .shadow(color: .green.opacity(0.3), radius: 6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Spacer()
            }
            .padding(20)
        }
    }
    
    // MARK: - Lock Screen Accessories
    
    private var circularAccessory: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 2) {
                Image(systemName: "arrow.down")
                    .font(.system(size: 8, weight: .bold))
                Text(entry.downloadSpeed.replacingOccurrences(of: "/s", with: ""))
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
    }
    
    private var rectangularAccessory: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 3) {
                    Image(systemName: "arrow.down")
                        .font(.system(size: 8, weight: .bold))
                    Text(entry.downloadSpeed)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .lineLimit(1)
                }
                HStack(spacing: 3) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 8, weight: .bold))
                    Text(entry.uploadSpeed)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .lineLimit(1)
                }
            }
        }
    }
    
    private var inlineAccessory: some View {
        HStack(spacing: 4) {
            Image(systemName: "arrow.down")
            Text(entry.downloadSpeed)
            Image(systemName: "arrow.up")
            Text(entry.uploadSpeed)
        }
        .font(.system(size: 13, weight: .medium, design: .monospaced))
    }
}

// MARK: - Widget Configuration

struct NetPulseWidget: Widget {
    let kind: String = "NetPulseWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SpeedTimelineProvider()) { entry in
            NetPulseWidgetEntryView(entry: entry)
                .containerBackground(.black, for: .widget)
        }
        .configurationDisplayName("NetPulse")
        .description("Real-time network speed monitor")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

// MARK: - Widget Bundle

@main
struct NetPulseWidgetBundle: WidgetBundle {
    var body: some Widget {
        NetPulseWidget()
    }
}
