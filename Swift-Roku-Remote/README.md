# Roku Remote App

A SwiftUI application that allows you to control your Roku device from your iPhone or iPad.

## Features

- **Network Discovery**: Automatically scans your local network to find available Roku devices
- **Device Connection**: Connect to any discovered Roku device
- **Remote Control**: Full-featured remote control interface with:
  - Directional pad (D-pad) for navigation
  - Volume controls
  - Playback controls (play, pause, rewind, fast forward)
  - Home and Back buttons
  - Quick app launch buttons (Netflix, YouTube, Spotify)
- **App Browser**: View and launch installed apps on your Roku device
- **Settings**: View device information and manage connections

## Requirements

- iOS 15.0 or later
- Xcode 14.0 or later
- Swift 5.7 or later
- Roku device on the same local network
- Roku device must have "Control by mobile apps" enabled in Settings

## Setup

1. Open the project in Xcode
2. Ensure your Roku device is on the same Wi-Fi network as your iOS device
3. On your Roku device, go to:
   - Settings > System > Advanced System Settings > Control by mobile apps > Network access
   - Set it to "Enabled"
4. Build and run the app on your iOS device
5. Tap "Scan for Devices" to discover your Roku device
6. Select your device from the list to connect

## API Endpoints Used

The app uses Roku's External Control Protocol (ECP) API:

- `POST /keypress/{key}` - Send key press commands
- `POST /keydown/{key}` - Send key down events
- `POST /keyup/{key}` - Send key up events
- `POST /launch/{appId}` - Launch an app
- `GET /query/device-info` - Get device information
- `GET /query/apps` - Get list of installed apps

## Project Structure

```
Swift-Roku-Remote/
├── RokuRemoteApp.swift          # App entry point
├── ContentView.swift             # Main navigation view
├── Models/
│   └── RokuDevice.swift          # Device model
├── Services/
│   ├── RokuDiscoveryService.swift # Network scanning service
│   └── RokuAPIService.swift      # API communication service
└── Views/
    ├── DeviceDiscoveryView.swift  # Device discovery UI
    ├── RemoteControlView.swift    # Remote control UI
    ├── AppsView.swift             # App browser UI
    └── SettingsView.swift         # Settings UI
```

## Permissions

The app requires local network access permission to scan for Roku devices. This permission is requested when you first tap "Scan for Devices".

## Notes

- The app uses both SSDP (Simple Service Discovery Protocol) and direct IP scanning to discover devices
- Network scanning may take a few seconds to complete
- Make sure your iOS device and Roku device are on the same Wi-Fi network
- Some Roku devices may require additional network permissions to be enabled

## License

This project is provided as-is for educational purposes.

