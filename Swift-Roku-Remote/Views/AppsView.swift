//
//  AppsView.swift
//  RokuRemote
//
//  Created on 2024
//

import SwiftUI

struct AppsView: View {
    let device: RokuDevice
    @StateObject private var apiService: RokuAPIService
    @State private var apps: [RokuApp] = []
    @State private var isLoading = true
    
    init(device: RokuDevice) {
        self.device = device
        _apiService = StateObject(wrappedValue: RokuAPIService(device: device))
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if isLoading {
                ProgressView()
                    .tint(.purple)
            } else if apps.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "app.badge")
                        .font(.system(size: 50))
                        .foregroundColor(.secondary)
                    Text("No apps found")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(apps) { app in
                            AppCard(app: app) {
                                Task {
                                    try? await apiService.launchApp(app.id)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Apps")
        .task {
            await loadApps()
        }
    }
    
    private func loadApps() async {
        isLoading = true
        do {
            apps = try await apiService.queryApps()
        } catch {
            print("Error loading apps: \(error)")
        }
        isLoading = false
    }
}

struct AppCard: View {
    let app: RokuApp
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: "app.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.purple)
                
                Text(app.name)
                    .font(.caption)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(width: 100, height: 100)
            .background(Color.gray.opacity(0.2))
            .cornerRadius(12)
        }
    }
}

