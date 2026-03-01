//
//  DeviceConnectionGateView.swift
//  RokuRemote
//
//  Created in 2026
//

import SwiftUI

struct DeviceConnectionGateView<ConnectedContent: View>: View {
    let device: RokuDevice
    @Binding var selectedDevice: RokuDevice?
    let content: (RokuDeviceInfo) -> ConnectedContent
    
    @StateObject private var apiService: RokuAPIService
    @State private var isChecking = true
    @State private var lastErrorMessage: String?
    @State private var deviceInfo: RokuDeviceInfo?
    
    init(device: RokuDevice, selectedDevice: Binding<RokuDevice?>, @ViewBuilder content: @escaping (RokuDeviceInfo) -> ConnectedContent) {
        self.device = device
        self._selectedDevice = selectedDevice
        self.content = content
        _apiService = StateObject(wrappedValue: RokuAPIService(device: device))
    }
    
    var body: some View {
        Group {
            if isChecking {
                ZStack {
                    Color.black.ignoresSafeArea()
                    VStack(spacing: 12) {
                        ProgressView()
                            .tint(.purple)
                        Text("Connecting to \(device.name)…")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                        Text(device.baseURL)
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                    .padding()
                }
            } else if lastErrorMessage != nil {
                ZStack {
                    Color.black.ignoresSafeArea()
                    VStack(spacing: 14) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 44))
                            .foregroundColor(.secondary)
                        
                        Text("Can’t reach your Roku")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text(lastErrorMessage ?? "Unknown error")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        VStack(spacing: 10) {
                            Button {
                                Task { await checkDeviceInfoAvailability() }
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.clockwise")
                                    Text("Retry")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            
                            Button(role: .destructive) {
                                selectedDevice = nil
                                DeviceStore.clear()
                            } label: {
                                HStack {
                                    Image(systemName: "xmark.circle")
                                    Text("Disconnect")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray.opacity(0.2))
                                .foregroundColor(.red)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 6)
                    }
                    .padding()
                }
            } else {
                if let deviceInfo {
                    content(deviceInfo)
                }
            }
        }
        .task {
            await checkDeviceInfoAvailability()
        }
    }
    
    @MainActor
    private func setChecking(_ checking: Bool, errorMessage: String?) {
        isChecking = checking
        lastErrorMessage = errorMessage
    }
    
    private func checkDeviceInfoAvailability() async {
        await MainActor.run { setChecking(true, errorMessage: nil) }
        
        do {
            let info = try await apiService.queryDeviceInfo()
            await MainActor.run {
                deviceInfo = info
                setChecking(false, errorMessage: nil)
            }
        } catch {
            let message = "Failed to call \(device.baseURL)/query/device-info"
            await MainActor.run {
                deviceInfo = nil
                setChecking(false, errorMessage: message)
            }
        }
    }
}

