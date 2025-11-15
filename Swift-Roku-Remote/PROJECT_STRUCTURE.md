# Project Structure

## Overview
This is a complete SwiftUI Roku Remote application that allows users to discover and control Roku devices on their local network.

## File Structure

```
Swift-Roku-Remote/
├── RokuRemoteApp.swift                    # App entry point (@main)
├── ContentView.swift                       # Main navigation controller
├── RokuRemote-Bridging-Header.h           # Objective-C bridging header for C functions
├── Info.plist                             # App configuration and permissions
│
├── Models/
│   └── RokuDevice.swift                   # Device data model
│
├── Services/
│   ├── RokuDiscoveryService.swift         # Network scanning and device discovery
│   └── RokuAPIService.swift               # Roku ECP API communication
│
├── Views/
│   ├── DeviceDiscoveryView.swift          # Device scanning and selection UI
│   ├── RemoteControlView.swift             # Main remote control interface
│   ├── AppsView.swift                     # Installed apps browser
│   └── SettingsView.swift                 # Device settings and info
│
├── Helpers/
│   └── RokuAppIDs.swift                   # Common Roku app ID constants
│
└── Documentation/
    ├── README.md                           # Project overview and features
    ├── SETUP.md                            # Setup instructions
    └── PROJECT_STRUCTURE.md                # This file
```

## Key Components

### Models
- **RokuDevice**: Represents a discovered Roku device with IP address, name, and connection info

### Services
- **RokuDiscoveryService**: 
  - Scans local network using SSDP and direct IP scanning
  - Requests network permissions
  - Discovers and lists available Roku devices
  
- **RokuAPIService**:
  - Sends key press commands (Home, Back, D-pad, etc.)
  - Launches apps by ID
  - Queries device info and installed apps
  - Implements all Roku ECP API endpoints

### Views
- **DeviceDiscoveryView**: Initial screen for scanning and selecting devices
- **RemoteControlView**: Main remote interface with:
  - D-pad navigation
  - Volume controls
  - Playback controls
  - Quick app launch buttons
  - Control mode selection
- **AppsView**: Grid view of installed apps with launch capability
- **SettingsView**: Device information and disconnect option

## API Endpoints Implemented

All endpoints use HTTP POST/GET to `http://{device-ip}:8060/`:

- `POST /keypress/{key}` - Send key commands
- `POST /keydown/{key}` - Key down events
- `POST /keyup/{key}` - Key up events
- `POST /launch/{appId}` - Launch applications
- `GET /query/device-info` - Get device information
- `GET /query/apps` - List installed apps

## Supported Keys

- Navigation: Up, Down, Left, Right, Select (OK)
- Control: Home, Back, Power
- Playback: Play, Pause, Rev (Rewind), Fwd (Fast Forward)
- Volume: VolumeUp, VolumeDown, VolumeMute
- Input: InputHDMI1-4, InputAV1, InputTuner

## Features

✅ Network device discovery (SSDP + direct scanning)
✅ User permission handling for network access
✅ Device connection and status display
✅ Full remote control interface
✅ App browser and launcher
✅ Settings and device info
✅ Modern SwiftUI design matching provided mockup
✅ Dark theme with purple accents

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+
- Local network access permission
- Roku device on same Wi-Fi network

