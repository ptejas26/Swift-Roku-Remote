//
//  DeviceStore.swift
//  RokuRemote
//
//  Created in 2026
//

import Foundation

enum DeviceStore {
    private static let savedDeviceKey = "savedRokuDevice"
    
    static func save(device: RokuDevice) {
        do {
            let data = try JSONEncoder().encode(device)
            UserDefaults.standard.set(data, forKey: savedDeviceKey)
        } catch {
            print("Failed to encode RokuDevice for storage: \(error)")
        }
    }
    
    static func load() -> RokuDevice? {
        guard let data = UserDefaults.standard.data(forKey: savedDeviceKey) else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(RokuDevice.self, from: data)
        } catch {
            print("Failed to decode stored RokuDevice: \(error)")
            return nil
        }
    }
    
    static func clear() {
        UserDefaults.standard.removeObject(forKey: savedDeviceKey)
    }
}

