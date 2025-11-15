# Setup Instructions

## Xcode Project Setup

1. **Create a new Xcode Project:**
   - Open Xcode
   - Select "Create a new Xcode project"
   - Choose "iOS" > "App"
   - Product Name: `RokuRemote`
   - Interface: SwiftUI
   - Language: Swift
   - Click "Next" and choose a location

2. **Add Files to Project:**
   - Copy all the Swift files from this directory into your Xcode project
   - Maintain the folder structure:
     - Models/
     - Services/
     - Views/
     - Helpers/

3. **Configure Bridging Header:**
   - In Xcode, go to your target's Build Settings
   - Search for "Objective-C Bridging Header"
   - Set it to: `RokuRemote/RokuRemote-Bridging-Header.h`

4. **Configure Info.plist:**
   - Replace the default Info.plist with the provided one, or add these keys:
     - `NSLocalNetworkUsageDescription`: "This app needs access to your local network to discover and connect to Roku devices."
     - `NSBonjourServices`: Array with `_roku._tcp`

5. **Enable Network Permissions:**
   - In your target's Capabilities, enable "Local Network" if available
   - For iOS 14+, the app will automatically request local network permission

6. **Build Settings:**
   - Minimum iOS Deployment Target: iOS 15.0
   - Swift Language Version: Swift 5.7

## Network Configuration

### On Your Roku Device:
1. Go to Settings > System > Advanced System Settings
2. Select "Control by mobile apps"
3. Set "Network access" to "Enabled"
4. Note: Some Roku devices may require you to enable "Control via mobile apps" in the Network settings

### On Your iOS Device:
- Ensure your iPhone/iPad is on the same Wi-Fi network as your Roku device
- When you first run the app and tap "Scan for Devices", iOS will prompt for local network permission
- Grant permission to allow network scanning

## Testing

1. Build and run the app on your iOS device (not simulator, as it needs real network access)
2. Tap "Scan for Devices"
3. Wait for your Roku device to appear (this may take 10-30 seconds)
4. Select your device
5. Test the remote control buttons

## Troubleshooting

### Device Not Found:
- Ensure both devices are on the same Wi-Fi network
- Check that Roku's "Control by mobile apps" is enabled
- Try restarting the Roku device
- Check your router's firewall settings (some routers block SSDP)

### Commands Not Working:
- Verify network access is enabled on Roku
- Check that the IP address is correct
- Ensure your iOS device has local network permission granted
- Try disconnecting and reconnecting

### Build Errors:
- Ensure the bridging header path is correct in Build Settings
- Check that all files are added to the target
- Verify Swift version compatibility

## Notes

- The app uses both SSDP discovery and direct IP scanning
- Network scanning may take time depending on your network size
- Some routers may block multicast traffic required for SSDP
- The app will fall back to direct IP scanning if SSDP fails

