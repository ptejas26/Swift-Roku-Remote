//
//  ContentView.swift
//  RokuRemote
//
//  Created on 2024
//

import SwiftUI

struct ContentView: View {
    @State private var selectedDevice: RokuDevice? = DeviceStore.load()
    
    var body: some View {
        NavigationView {
            Group {
                if let device = selectedDevice {
                    DeviceConnectionGateView(device: device, selectedDevice: $selectedDevice) { deviceInfo in
                        MainTabView(device: device, deviceInfo: deviceInfo, selectedDevice: $selectedDevice)
                    }
                } else {
                    DeviceDiscoveryView(selectedDevice: $selectedDevice)
                }
            }
        }
        .onChange(of: selectedDevice) { newValue in
            if let device = newValue {
                DeviceStore.save(device: device)
            } else {
                DeviceStore.clear()
            }
        }
    }
}

struct MainTabView: View {
    let device: RokuDevice
    let deviceInfo: RokuDeviceInfo
    @Binding var selectedDevice: RokuDevice?
    
    var body: some View {
        TabView {
            RemoteControlView(device: device, deviceInfo: deviceInfo)
                .tabItem {
                    Label("Remote", systemImage: "rectangle.connected.to.line.below")
                }
            
            AppsView(device: device)
                .tabItem {
                    Label("Apps", systemImage: "app.badge")
                }
            
            SettingsView(device: device, selectedDevice: $selectedDevice)
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .accentColor(.purple)
    }
}

