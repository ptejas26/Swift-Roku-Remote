//
//  SettingsView.swift
//  RokuRemote
//
//  Created on 2024
//

import SwiftUI

struct SettingsView: View {
    let device: RokuDevice
    @Binding var selectedDevice: RokuDevice?
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            List {
                Section("Device Information") {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(device.name)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("IP Address")
                        Spacer()
                        Text(device.ipAddress)
                            .foregroundColor(.secondary)
                    }
                    
                    if let deviceType = device.deviceType {
                        HStack {
                            Text("Model")
                            Spacer()
                            Text(deviceType)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if let serialNumber = device.serialNumber {
                        HStack {
                            Text("Serial Number")
                            Spacer()
                            Text(serialNumber)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .listRowBackground(Color.gray.opacity(0.1))
                
                Section {
                    Button(role: .destructive) {
                        selectedDevice = nil
                        DeviceStore.clear()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Disconnect Device")
                            Spacer()
                        }
                    }
                }
                .listRowBackground(Color.gray.opacity(0.1))
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Settings")
    }
}

