//
//  RokuDevice.swift
//  RokuRemote
//
//  Created on 2024
//

import Foundation

struct RokuDevice: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let ipAddress: String
    let port: Int
    let serialNumber: String?
    let deviceType: String?
    
    var baseURL: String {
        return "http://\(ipAddress):\(port)"
    }
    
    init(id: String? = nil, name: String, ipAddress: String, port: Int = 8060, serialNumber: String? = nil, deviceType: String? = nil) {
        self.id = id ?? UUID().uuidString
        self.name = name
        self.ipAddress = ipAddress
        self.port = port
        self.serialNumber = serialNumber
        self.deviceType = deviceType
    }
}

