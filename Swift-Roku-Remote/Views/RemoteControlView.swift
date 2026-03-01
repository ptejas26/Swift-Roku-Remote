//
//  RemoteControlView.swift
//  RokuRemote
//
//  Created on 2024
//

import SwiftUI

struct RemoteControlView: View {
    let device: RokuDevice
    let deviceInfo: RokuDeviceInfo
    @StateObject private var apiService: RokuAPIService
    @State private var controlMode: ControlMode = .cast
    
    init(device: RokuDevice, deviceInfo: RokuDeviceInfo) {
        self.device = device
        self.deviceInfo = deviceInfo
        _apiService = StateObject(wrappedValue: RokuAPIService(device: device))
    }
    
    var body: some View {
        ZStack {
            Color(red: 0.173, green: 0.173, blue: 0.173).ignoresSafeArea() // #2C2C2C dark gray
            
            ScrollView {
                VStack(spacing: 20) {
                    // Device Control Section
                    deviceControlSection
                    
                    // D-Pad
                    dPadSection
                    
                    // Function Buttons
                    functionButtonsSection
                    
                    // Playback Controls
                    playbackControlsSection
                    
                    // App Shortcuts
                    appShortcutsSection
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !supportsKeyboardMode, controlMode == .keyboard {
                controlMode = .cast
            }
        }
    }
    
    private var supportsKeyboardMode: Bool { deviceInfo.supportsECSTextEdit }
    private var supportsMicrophone: Bool { deviceInfo.supportsECSMicrophone }
    private var supportsPowerControl: Bool { deviceInfo.isTV || deviceInfo.supportsCECPowerControl }
    private var supportsVolumeControl: Bool { deviceInfo.isTV || deviceInfo.supportsCECVolumeControl }
    
    // MARK: - Device Control Section
    
    private var deviceControlSection: some View {
        VStack(spacing: 12) {
            HStack {
                // Power Button
                if supportsPowerControl {
                    Button(action: {
                        Task {
                            do {
                                try await apiService.sendKeyPress(.power)
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                    }) {
                        Image(systemName: "power")
                            .font(.title2)
                            .foregroundColor(.red)
                            .frame(width: 44, height: 44)
                            .overlay(
                                Circle()
                                    .stroke(Color.red, lineWidth: 2)
                            )
                    }
                } else {
                    Color.clear
                        .frame(width: 44, height: 44)
                }
                
                Spacer()
                
                // Device Info
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text(device.name)
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    
                    // Control Mode Buttons
                    HStack(spacing: 8) {
                        ControlModeButton(
                            mode: .cast,
                            isSelected: controlMode == .cast,
                            icon: "rectangle.connected.to.line.below"
                        ) {
                            controlMode = .cast
                        }
                        
                        ControlModeButton(
                            mode: .pointer,
                            isSelected: controlMode == .pointer,
                            icon: "hand.point.up.left"
                        ) {
                            controlMode = .pointer
                        }
                        
                        if supportsKeyboardMode {
                            ControlModeButton(
                                mode: .keyboard,
                                isSelected: controlMode == .keyboard,
                                icon: "123.rectangle"
                            ) {
                                controlMode = .keyboard
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Cast/Connection Button
                Button(action: {
                    // Toggle connection or show cast options
                }) {
                    Image(systemName: "wifi")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.gray.opacity(0.3))
                        .clipShape(Circle())
                }
            }
            .padding()
            .background(Color.gray.opacity(0.2))
            .cornerRadius(16)
        }
    }
    
    // MARK: - D-Pad Section
    
    private var dPadSection: some View {
        ZStack {
            // Main plus-shaped button
            PlusShape()
                .fill(Color(red: 0.416, green: 0.106, blue: 0.604)) // #6A1B9A purple
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
            
            // Darker purple OK button in center
            Button(action: {
                Task {
                    do {
                        try await apiService.sendKeyPress(.select)
                    } catch {
                        print(error.localizedDescription)
                    }
                }
            }) {
                Text("OK")
                    .font(.system(size: 18, weight: .semibold, design: .default))
                    .foregroundColor(.white)
                    .frame(width: 70, height: 70)
                    .background(Color(red: 0.290, green: 0.078, blue: 0.549)) // #4A148C darker purple
                    .clipShape(Circle())
            }
            
            // Up Arrow - positioned on top arm
            Button(action: {
                Task {
                    do {
                        try await apiService.sendKeyPress(.up)
                    } catch {
                        print(error.localizedDescription)
                    }
                }
            }) {
                Image(systemName: "chevron.up")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .contentShape(Rectangle())
            }
            .offset(x: 0, y: -70)
            
            // Down Arrow - positioned on bottom arm
            Button(action: {
                Task {
                    try? await apiService.sendKeyPress(.down)
                }
            }) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .contentShape(Rectangle())
            }
            .offset(x: 0, y: 70)
            
            // Left Arrow - positioned on left arm
            Button(action: {
                Task {
                    try? await apiService.sendKeyPress(.left)
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .contentShape(Rectangle())
            }
            .offset(x: -70, y: 0)
            
            // Right Arrow - positioned on right arm
            Button(action: {
                Task {
                    try? await apiService.sendKeyPress(.right)
                }
            }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .contentShape(Rectangle())
            }
            .offset(x: 70, y: 0)
        }
        .frame(width: 200, height: 200)
        .padding(.vertical, 20)
    }
    
    // MARK: - Function Buttons Section
    
    private var functionButtonsSection: some View {
        VStack(spacing: 12) {
            // Volume Row
            HStack(spacing: 12) {
                if supportsVolumeControl {
                    FunctionButton(icon: "speaker.slash") {
                        Task {
                            do {
                                try await apiService.sendKeyPress(.volumeMute)
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                    }
                    
                    FunctionButton(icon: "speaker.wave.1") {
                        Task {
                            do {
                                try await apiService.sendKeyPress(.volumeDown)
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                    }
                    
                    FunctionButton(icon: "speaker.wave.3") {
                        Task {
                            do {
                                try await apiService.sendKeyPress(.volumeUp)
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                    }
                } else {
                    // Keep right-side layout stable when volume is unsupported.
                    Spacer()
                }
                
                Spacer()
                
                FunctionButton(icon: "arrow.clockwise") {
                    // Refresh action
                }
            }
            
            // Control Row
            HStack(spacing: 12) {
                if supportsMicrophone {
                    FunctionButton(icon: "mic") {
                        // Microphone action
                    }
                }
                
                if supportsKeyboardMode {
                    FunctionButton(icon: "keyboard") {
                        // Keyboard action
                    }
                }
                
                FunctionButton(icon: "house.fill") {
                    Task {
                        try? await apiService.sendKeyPress(.home)
                    }
                }
                
                FunctionButton(icon: "arrowshape.turn.up.left") {
                    Task {
                        try? await apiService.sendKeyPress(.back)
                    }
                }
            }
        }
    }
    
    // MARK: - Playback Controls Section
    
    private var playbackControlsSection: some View {
        HStack(spacing: 12) {
            PlaybackButton(icon: "backward.fill") {
                Task {
                    try? await apiService.sendKeyPress(.reverse)
                }
            }
            
            PlaybackButton(icon: "playpause.fill") {
                Task {
                    try? await apiService.sendKeyPress(.play)
                }
            }
            
            PlaybackButton(icon: "forward.fill") {
                Task {
                    try? await apiService.sendKeyPress(.forward)
                }
            }
        }
    }
    
    // MARK: - App Shortcuts Section
    
    private var appShortcutsSection: some View {
        HStack(spacing: 12) {
            AppShortcutButton(appName: "Netflix", color: .red, systemIconName: "play.rectangle.fill") {
                Task {
                    try? await apiService.launchApp(RokuAppIDs.netflix)
                }
            }
            
            AppShortcutButton(appName: "YouTube", color: .red, systemIconName: "play.rectangle.on.rectangle.fill") {
                Task {
                    try? await apiService.launchApp(RokuAppIDs.youtube)
                }
            }
            
            AppShortcutButton(appName: "Spotify", color: .green, systemIconName: "music.note.list") {
                Task {
                    try? await apiService.launchApp(RokuAppIDs.spotify)
                }
            }
        }
    }
}

// MARK: - Control Mode

enum ControlMode {
    case cast
    case pointer
    case keyboard
}

// MARK: - Supporting Views

struct ControlModeButton: View {
    let mode: ControlMode
    let isSelected: Bool
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.white)
                .frame(width: 32, height: 24)
                .background(isSelected ? Color.purple : Color.gray.opacity(0.3))
                .cornerRadius(6)
        }
    }
}

struct FunctionButton: View {
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
                .background(Color.gray.opacity(0.3))
                .clipShape(Circle())
        }
    }
}

struct PlaybackButton: View {
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 80, height: 44)
                .background(Color.gray.opacity(0.3))
                .cornerRadius(12)
        }
    }
}

struct AppShortcutButton: View {
    let appName: String
    let color: Color
    let systemIconName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: systemIconName)
                    .font(.system(size: 16, weight: .semibold))
                Text(appName)
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                LinearGradient(
                    colors: [color.opacity(0.9), color.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(12)
            .shadow(color: color.opacity(0.5), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Plus Shape

struct PlusShape: Shape {
    var cornerRadius: CGFloat = 20
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let centerX = rect.midX
        let centerY = rect.midY
        let armWidth: CGFloat = 50
        let armLength: CGFloat = 90
        
        // Calculate positions
        let verticalTop = centerY - armLength / 2
        let verticalBottom = centerY + armLength / 2
        let verticalLeft = centerX - armWidth / 2
        let verticalRight = centerX + armWidth / 2
        
        let horizontalLeft = centerX - armLength / 2
        let horizontalRight = centerX + armLength / 2
        let horizontalTop = centerY - armWidth / 2
        let horizontalBottom = centerY + armWidth / 2
        
        // Build the plus shape as a single unified path
        // Start from top-left of vertical arm
        path.move(to: CGPoint(x: verticalLeft + cornerRadius, y: verticalTop))
        
        // Top edge of vertical arm
        path.addLine(to: CGPoint(x: verticalRight - cornerRadius, y: verticalTop))
        path.addQuadCurve(
            to: CGPoint(x: verticalRight, y: verticalTop + cornerRadius),
            control: CGPoint(x: verticalRight, y: verticalTop)
        )
        
        // Right edge down to horizontal arm
        path.addLine(to: CGPoint(x: verticalRight, y: horizontalTop + cornerRadius))
        path.addQuadCurve(
            to: CGPoint(x: verticalRight + cornerRadius, y: horizontalTop),
            control: CGPoint(x: verticalRight, y: horizontalTop)
        )
        
        // Top edge of horizontal arm (right)
        path.addLine(to: CGPoint(x: horizontalRight - cornerRadius, y: horizontalTop))
        path.addQuadCurve(
            to: CGPoint(x: horizontalRight, y: horizontalTop + cornerRadius),
            control: CGPoint(x: horizontalRight, y: horizontalTop)
        )
        
        // Right edge of horizontal arm
        path.addLine(to: CGPoint(x: horizontalRight, y: horizontalBottom - cornerRadius))
        path.addQuadCurve(
            to: CGPoint(x: horizontalRight - cornerRadius, y: horizontalBottom),
            control: CGPoint(x: horizontalRight, y: horizontalBottom)
        )
        
        // Bottom edge of horizontal arm (right)
        path.addLine(to: CGPoint(x: verticalRight + cornerRadius, y: horizontalBottom))
        path.addQuadCurve(
            to: CGPoint(x: verticalRight, y: horizontalBottom - cornerRadius),
            control: CGPoint(x: verticalRight, y: horizontalBottom)
        )
        
        // Right edge down to bottom
        path.addLine(to: CGPoint(x: verticalRight, y: verticalBottom - cornerRadius))
        path.addQuadCurve(
            to: CGPoint(x: verticalRight - cornerRadius, y: verticalBottom),
            control: CGPoint(x: verticalRight, y: verticalBottom)
        )
        
        // Bottom edge of vertical arm
        path.addLine(to: CGPoint(x: verticalLeft + cornerRadius, y: verticalBottom))
        path.addQuadCurve(
            to: CGPoint(x: verticalLeft, y: verticalBottom - cornerRadius),
            control: CGPoint(x: verticalLeft, y: verticalBottom)
        )
        
        // Left edge up to horizontal arm
        path.addLine(to: CGPoint(x: verticalLeft, y: horizontalBottom - cornerRadius))
        path.addQuadCurve(
            to: CGPoint(x: verticalLeft - cornerRadius, y: horizontalBottom),
            control: CGPoint(x: verticalLeft, y: horizontalBottom)
        )
        
        // Bottom edge of horizontal arm (left)
        path.addLine(to: CGPoint(x: horizontalLeft + cornerRadius, y: horizontalBottom))
        path.addQuadCurve(
            to: CGPoint(x: horizontalLeft, y: horizontalBottom - cornerRadius),
            control: CGPoint(x: horizontalLeft, y: horizontalBottom)
        )
        
        // Left edge of horizontal arm
        path.addLine(to: CGPoint(x: horizontalLeft, y: horizontalTop + cornerRadius))
        path.addQuadCurve(
            to: CGPoint(x: horizontalLeft + cornerRadius, y: horizontalTop),
            control: CGPoint(x: horizontalLeft, y: horizontalTop)
        )
        
        // Top edge of horizontal arm (left)
        path.addLine(to: CGPoint(x: verticalLeft - cornerRadius, y: horizontalTop))
        path.addQuadCurve(
            to: CGPoint(x: verticalLeft, y: horizontalTop + cornerRadius),
            control: CGPoint(x: verticalLeft, y: horizontalTop)
        )
        
        // Left edge back to top
        path.addLine(to: CGPoint(x: verticalLeft, y: verticalTop + cornerRadius))
        path.addQuadCurve(
            to: CGPoint(x: verticalLeft + cornerRadius, y: verticalTop),
            control: CGPoint(x: verticalLeft, y: verticalTop)
        )
        
        path.closeSubpath()
        return path
    }
}

#Preview {
    RemoteControlView(
        device: RokuDevice(name: "Roku 3", ipAddress: "192.168.100.15"),
        deviceInfo: RokuDeviceInfo(values: [
            "is-tv": "false",
            "supports-ecs-textedit": "true",
            "supports-ecs-microphone": "true",
            "supports-cec-power-control": "false",
            "supports-cec-audio-volume-control": "false"
        ])
    )
}
