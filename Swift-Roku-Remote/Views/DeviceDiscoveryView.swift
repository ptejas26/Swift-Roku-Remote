//
//  DeviceDiscoveryView.swift
//  RokuRemote
//
//  Created on 2024
//

import SwiftUI

struct DeviceDiscoveryView: View {
    @StateObject private var discoveryService = RokuDiscoveryService()
    @Binding var selectedDevice: RokuDevice?
    @State private var showPermissionAlert = false
    @State private var showSaveSheet = false
    @State private var pendingDevice: RokuDevice?
    @State private var customName: String = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "tv")
                .font(.system(size: 60))
                .foregroundColor(.purple)
                .padding(.top, 40)
            
            Text("Discover Roku Devices")
                .font(.title)
                .fontWeight(.bold)
            
            Text("We'll scan your network to find available Roku devices")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if discoveryService.isScanning {
                ProgressView()
                    .padding()
                Text("Scanning network...")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if !discoveryService.discoveredDevices.isEmpty {
                List {
                    ForEach(discoveryService.discoveredDevices) { device in
                        DeviceRow(device: device) {
                            pendingDevice = device
                            customName = device.name
                            showSaveSheet = true
                        }
                    }
                }
                .listStyle(.plain)
            } else if !discoveryService.isScanning && discoveryService.discoveredDevices.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    Text("No devices found")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text("Make sure your Roku device is on the same network")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            
            Spacer()
            
            Button(action: {
                discoveryService.startScanning()
            }) {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text(discoveryService.isScanning ? "Scanning..." : "Scan for Devices")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.purple)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(discoveryService.isScanning)
            .padding(.horizontal)
            .padding(.bottom)
        }
        .navigationTitle("Devices")
        .alert("Network Permission", isPresented: $showPermissionAlert) {
            Button("Allow") {
                discoveryService.startScanning()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This app needs permission to scan your local network to discover Roku devices.")
        }
        .sheet(isPresented: $showSaveSheet) {
            NavigationView {
                VStack(spacing: 20) {
                    Text("Save Roku Device")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.top)
                    
                    if let device = pendingDevice {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Detected name: \(device.name)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Text("IP: \(device.ipAddress)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Custom name")
                            .font(.subheadline)
                        
                        TextField("Living Room Roku", text: $customName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            showSaveSheet = false
                            pendingDevice = nil
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            guard let baseDevice = pendingDevice else {
                                showSaveSheet = false
                                return
                            }
                            
                            let trimmedName = customName.trimmingCharacters(in: .whitespacesAndNewlines)
                            let finalName = trimmedName.isEmpty ? baseDevice.name : trimmedName
                            
                            let savedDevice = RokuDevice(
                                id: baseDevice.id,
                                name: finalName,
                                ipAddress: baseDevice.ipAddress,
                                port: baseDevice.port,
                                serialNumber: baseDevice.serialNumber,
                                deviceType: baseDevice.deviceType
                            )
                            
                            selectedDevice = savedDevice
                            showSaveSheet = false
                            pendingDevice = nil
                        }
                    }
                }
            }
        }
    }
}

struct DeviceRow: View {
    let device: RokuDevice
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack {
                Image(systemName: "tv.fill")
                    .font(.title2)
                    .foregroundColor(.purple)
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(device.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(device.ipAddress)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    if let deviceType = device.deviceType {
                        Text(deviceType)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 8)
        }
    }
}

