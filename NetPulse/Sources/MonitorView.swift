import SwiftUI

/// Main monitoring view with terminal/HUD style
struct MonitorView: View {
    @StateObject private var viewModel = MonitorViewModel()
    
    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                Spacer()
                
                // Speed display
                speedDisplay
                
                Spacer()
                
                // Control button
                controlButton
                    .padding(.bottom, 60)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.startIfNeeded()
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("NET//PULSE")
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(.green.opacity(0.6))
            
            Spacer()
            
            Circle()
                .fill(viewModel.isMonitoring ? Color.green : Color.red)
                .frame(width: 8, height: 8)
                .shadow(color: viewModel.isMonitoring ? .green : .red, radius: 4)
            
            Text(viewModel.isMonitoring ? "LIVE" : "OFF")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(viewModel.isMonitoring ? .green : .red)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }
    
    // MARK: - Speed Display
    private var speedDisplay: some View {
        VStack(spacing: 32) {
            // Download
            speedColumn(
                icon: "arrow.down",
                label: "DOWNLOAD",
                speed: viewModel.downloadSpeed,
                color: .cyan
            )
            
            // Upload
            speedColumn(
                icon: "arrow.up",
                label: "UPLOAD",
                speed: viewModel.uploadSpeed,
                color: .green
            )
        }
    }
    
    private func speedColumn(icon: String, label: String, speed: String, color: Color) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(color)
                
                Text(label)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(color.opacity(0.6))
            }
            
            Text(speed)
                .font(.system(size: 42, weight: .light, design: .monospaced))
                .foregroundColor(color)
                .shadow(color: color.opacity(0.3), radius: 8)
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.3), value: speed)
        }
    }
    
    // MARK: - Control Button
    private var controlButton: some View {
        Button {
            viewModel.toggle()
        } label: {
            Text(viewModel.isMonitoring ? "■ STOP" : "▶ START")
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(viewModel.isMonitoring ? .red : .green)
                .frame(width: 160, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(viewModel.isMonitoring ? Color.red : Color.green, lineWidth: 1.5)
                )
        }
    }
}

#Preview {
    MonitorView()
}
