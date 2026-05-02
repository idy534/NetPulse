import WidgetKit
import SwiftUI
import ActivityKit

// MARK: - Activity Widget for Dynamic Island

/// Entry point bundle for the Activity Widget extension
@main
struct NetPulseActivityWidgetBundle: WidgetBundle {
    var body: some Widget {
        NetPulseActivityWidget()
    }
}

struct NetPulseActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: NetPulseActivityAttributes.self) { context in
            // MARK: Lock Screen Banner
            lockScreenBanner(context: context)
        } dynamicIsland: { context in
            // MARK: Dynamic Island
            DynamicIsland {
                // Expanded UI (long press)
                DynamicIslandExpandedRegion(.leading) {
                    expandedLeading(context: context)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    expandedTrailing(context: context)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    expandedBottom(context: context)
                }
                DynamicIslandExpandedRegion(.center) {
                    expandedCenter(context: context)
                }
            } compactLeading: {
                // Compact leading (small pill)
                compactLeading(context: context)
            } compactTrailing: {
                // Compact trailing (small pill)
                compactTrailing(context: context)
            } minimal: {
                // Minimal (when multiple activities)
                minimalView(context: context)
            }
            .keylineTint(.cyan)
        }
    }
    
    // MARK: - Lock Screen Banner
    @ViewBuilder
    private func lockScreenBanner(context: ActivityViewContext<NetPulseActivityAttributes>) -> some View {
        HStack {
            // App icon area
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.black)
                    .frame(width: 40, height: 40)
                Image(systemName: "wifi")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.cyan)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("NetPulse")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.cyan)
                        Text(context.state.downloadSpeed)
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.cyan)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.green)
                        Text(context.state.uploadSpeed)
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.green)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .activityBackgroundTint(Color.black.opacity(0.8))
        .activitySystemActionForegroundColor(.cyan)
    }
    
    // MARK: - Expanded Dynamic Island
    
    @ViewBuilder
    private func expandedLeading(context: ActivityViewContext<NetPulseActivityAttributes>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: "arrow.down")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.cyan)
                Text("DL")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundColor(.cyan.opacity(0.6))
            }
            Text(context.state.downloadSpeed)
                .font(.system(size: 16, weight: .semibold, design: .monospaced))
                .foregroundColor(.cyan)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
    
    @ViewBuilder
    private func expandedTrailing(context: ActivityViewContext<NetPulseActivityAttributes>) -> some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 4) {
                Text("UL")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundColor(.green.opacity(0.6))
                Image(systemName: "arrow.up")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.green)
            }
            Text(context.state.uploadSpeed)
                .font(.system(size: 16, weight: .semibold, design: .monospaced))
                .foregroundColor(.green)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
    
    @ViewBuilder
    private func expandedBottom(context: ActivityViewContext<NetPulseActivityAttributes>) -> some View {
        HStack {
            // Mini bar visualization
            HStack(spacing: 2) {
                ForEach(0..<8, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(barColor(for: context.state.downloadBps, index: i))
                        .frame(width: 4, height: barHeight(for: context.state.downloadBps, index: i))
                }
            }
            
            Spacer()
            
            Text("NET//PULSE")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.green.opacity(0.4))
            
            Spacer()
            
            HStack(spacing: 2) {
                ForEach(0..<8, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(barColor(for: context.state.uploadBps, index: i))
                        .frame(width: 4, height: barHeight(for: context.state.uploadBps, index: i))
                }
            }
        }
        .padding(.top, 4)
    }
    
    @ViewBuilder
    private func expandedCenter(context: ActivityViewContext<NetPulseActivityAttributes>) -> some View {
        Image(systemName: "wifi")
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(.cyan)
    }
    
    // MARK: - Compact Dynamic Island
    
    @ViewBuilder
    private func compactLeading(context: ActivityViewContext<NetPulseActivityAttributes>) -> some View {
        HStack(spacing: 3) {
            Image(systemName: "arrow.down")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.cyan)
            Text(compactSpeed(context.state.downloadBps))
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(.cyan)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
    }
    
    @ViewBuilder
    private func compactTrailing(context: ActivityViewContext<NetPulseActivityAttributes>) -> some View {
        HStack(spacing: 3) {
            Text(compactSpeed(context.state.uploadBps))
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(.green)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Image(systemName: "arrow.up")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.green)
        }
    }
    
    @ViewBuilder
    private func minimalView(context: ActivityViewContext<NetPulseActivityAttributes>) -> some View {
        Image(systemName: "wifi")
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(.cyan)
    }
    
    // MARK: - Helpers
    
    private func compactSpeed(_ bps: Double) -> String {
        switch bps {
        case 0..<1024:
            return String(format: "%.0f", bps)
        case 1024..<(1024 * 1024):
            return String(format: "%.0fK", bps / 1024)
        case (1024 * 1024)..<(1024 * 1024 * 1024):
            return String(format: "%.1fM", bps / (1024 * 1024))
        default:
            return String(format: "%.1fG", bps / (1024 * 1024 * 1024))
        }
    }
    
    private func barHeight(for bps: Double, index: Int) -> CGFloat {
        let normalized = min(bps / (1024 * 1024), 1.0) // Normalize to 1 MB/s max
        let base = CGFloat(index) / 8.0
        return max(4, CGFloat(16) * CGFloat(base * normalized + 0.2))
    }
    
    private func barColor(for bps: Double, index: Int) -> Color {
        let threshold = Double(index) / 8.0
        let normalized = min(bps / (1024 * 1024), 1.0)
        if normalized > threshold {
            return .cyan.opacity(0.8)
        }
        return .cyan.opacity(0.15)
    }
}
