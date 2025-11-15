//
//  ContentView.swift
//  RokuRemote
//
//  Created on 2024
//

import SwiftUI

struct ContentView: View {
    @State private var selectedDevice: RokuDevice?
    
    var body: some View {
        NavigationView {
            Group {
                if let device = selectedDevice {
                    MainTabView(device: device, selectedDevice: $selectedDevice)
                } else {
                    DeviceDiscoveryView(selectedDevice: $selectedDevice)
                }
            }
        }
    }
}

struct MainTabView: View {
    let device: RokuDevice
    @Binding var selectedDevice: RokuDevice?
    
    var body: some View {
        TabView {
            RemoteControlView(device: device)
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

