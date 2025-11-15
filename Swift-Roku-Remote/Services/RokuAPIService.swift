//
//  RokuAPIService.swift
//  RokuRemote
//
//  Created on 2024
//

import Foundation

class RokuAPIService: ObservableObject {
    private let device: RokuDevice
    
    init(device: RokuDevice) {
        self.device = device
    }
    
    // MARK: - Key Press Commands
    
    func sendKeyPress(_ key: RokuKey) async throws {
        let url = URL(string: "\(device.baseURL)/keypress/\(key.rawValue)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 5.0
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse,
           httpResponse.statusCode != 200 {
            throw RokuAPIError.invalidResponse
        }
    }
    
    func sendKeyDown(_ key: RokuKey) async throws {
        let url = URL(string: "\(device.baseURL)/keydown/\(key.rawValue)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 5.0
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse,
           httpResponse.statusCode != 200 {
            throw RokuAPIError.invalidResponse
        }
    }
    
    func sendKeyUp(_ key: RokuKey) async throws {
        let url = URL(string: "\(device.baseURL)/keyup/\(key.rawValue)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 5.0
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse,
           httpResponse.statusCode != 200 {
            throw RokuAPIError.invalidResponse
        }
    }
    
    // MARK: - App Launch Commands
    
    func launchApp(_ appId: String) async throws {
        let url = URL(string: "\(device.baseURL)/launch/\(appId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 5.0
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse,
           httpResponse.statusCode != 200 {
            throw RokuAPIError.invalidResponse
        }
    }
    
    // MARK: - Query Commands
    
    func queryDeviceInfo() async throws -> [String: String] {
        let url = URL(string: "\(device.baseURL)/query/device-info")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse,
           httpResponse.statusCode == 200,
           let xmlString = String(data: data, encoding: .utf8) {
            return parseDeviceInfo(xmlString)
        }
        
        throw RokuAPIError.invalidResponse
    }
    
    func queryApps() async throws -> [RokuApp] {
        let url = URL(string: "\(device.baseURL)/query/apps")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse,
           httpResponse.statusCode == 200,
           let xmlString = String(data: data, encoding: .utf8) {
            return parseApps(xmlString)
        }
        
        throw RokuAPIError.invalidResponse
    }
    
    // MARK: - Helper Methods
    
    private func parseDeviceInfo(_ xml: String) -> [String: String] {
        var info: [String: String] = [:]
        let tags = ["friendly-name", "model-name", "serial-number", "device-id", "vendor-name", "model-number"]
        
        for tag in tags {
            if let value = extractValue(from: xml, tag: tag) {
                info[tag] = value
            }
        }
        
        return info
    }
    
    private func parseApps(_ xml: String) -> [RokuApp] {
        var apps: [RokuApp] = []
        let pattern = "<app id=\"(.*?)\".*?>(.*?)</app>"
        
        if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
            let matches = regex.matches(in: xml, options: [], range: NSRange(xml.startIndex..., in: xml))
            
            for match in matches {
                if match.numberOfRanges >= 3,
                   let idRange = Range(match.range(at: 1), in: xml),
                   let nameRange = Range(match.range(at: 2), in: xml) {
                    let id = String(xml[idRange])
                    let name = String(xml[nameRange])
                    apps.append(RokuApp(id: id, name: name))
                }
            }
        }
        
        return apps
    }
    
    private func extractValue(from xml: String, tag: String) -> String? {
        let pattern = "<\(tag)>(.*?)</\(tag)>"
        if let regex = try? NSRegularExpression(pattern: pattern, options: []),
           let match = regex.firstMatch(in: xml, options: [], range: NSRange(xml.startIndex..., in: xml)),
           let range = Range(match.range(at: 1), in: xml) {
            return String(xml[range])
        }
        return nil
    }
}

// MARK: - Roku Key Enum

enum RokuKey: String {
    case home = "Home"
    case back = "Back"
    case up = "Up"
    case down = "Down"
    case left = "Left"
    case right = "Right"
    case select = "Select"
    case play = "Play"
    case reverse = "Rev"
    case forward = "Fwd"
    case pause = "Pause"
    case power = "Power"
    case powerOn = "PowerOn"
    case powerOff = "PowerOff"
    case volumeUp = "VolumeUp"
    case volumeDown = "VolumeDown"
    case volumeMute = "VolumeMute"
    case channelUp = "ChannelUp"
    case channelDown = "ChannelDown"
    case inputTuner = "InputTuner"
    case inputHDMI1 = "InputHDMI1"
    case inputHDMI2 = "InputHDMI2"
    case inputHDMI3 = "InputHDMI3"
    case inputHDMI4 = "InputHDMI4"
    case inputAV1 = "InputAV1"
}

// MARK: - Roku App Model

struct RokuApp: Identifiable {
    let id: String
    let name: String
}

// MARK: - Error Types

enum RokuAPIError: Error {
    case invalidResponse
    case networkError
    case deviceNotFound
}

