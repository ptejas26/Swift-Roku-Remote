//
//  RokuDiscoveryService.swift
//  RokuRemote
//
//  Created on 2024
//

import Foundation
import Network
import SystemConfiguration

class RokuDiscoveryService: ObservableObject {
    @Published var discoveredDevices: [RokuDevice] = []
    @Published var isScanning = false
    @Published var hasPermission = false
    
    private let rokuServiceType = "roku:ecp"
    private var discoveryTask: Task<Void, Never>?
    
    func requestPermission() async -> Bool {
        // In a real app, you might want to show an alert explaining why network scanning is needed
        // For now, we'll assume permission is granted when user initiates scan
        return true
    }
    
    func startScanning() {
        guard !isScanning else { return }
        
        isScanning = true
        discoveredDevices = []
        
        discoveryTask = Task {
            await requestPermission()
            await scanForRokuDevices()
        }
    }
    
    func stopScanning() {
        discoveryTask?.cancel()
        discoveryTask = nil
        isScanning = false
    }
    
    private func scanForRokuDevices() async {
        // SSDP Discovery for Roku devices
        // Roku devices respond to SSDP M-SEARCH requests
        
        let ssdpMessage = """
        M-SEARCH * HTTP/1.1\r
        HOST: 239.255.255.250:1900\r
        MAN: "ssdp:discover"\r
        ST: roku:ecp\r
        MX: 3\r
        \r\n
        """
        
        // Get local network interface
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "NetworkMonitor")
        
        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
                Task {
                    await self.performSSDPSearch()
                }
            }
        }
        
        monitor.start(queue: queue)
        
        // Also try direct IP scanning on common subnet ranges
        await scanLocalNetwork()
    }
    
    private func performSSDPSearch() async {
        // SSDP multicast discovery
        let multicastGroup = "239.255.255.250"
        let port: UInt16 = 1900
        
        // Create UDP socket for SSDP
        let connection = NWConnection(host: NWEndpoint.Host(multicastGroup), port: NWEndpoint.Port(integerLiteral: port), using: .udp)
        
        connection.stateUpdateHandler = { state in
            switch state {
            case .ready:
                // Send SSDP M-SEARCH
                let message = """
                M-SEARCH * HTTP/1.1\r
                HOST: \(multicastGroup):\(port)\r
                MAN: "ssdp:discover"\r
                ST: roku:ecp\r
                MX: 3\r
                \r\n
                """
                
                if let data = message.data(using: .utf8) {
                    connection.send(content: data, completion: .contentProcessed { error in
                        if let error = error {
                            print("SSDP send error: \(error)")
                        }
                    })
                }
            default:
                break
            }
        }
        
        connection.start(queue: .global())
        
        // Listen for responses
        connection.receiveMessage { data, context, isComplete, error in
            if let data = data, let response = String(data: data, encoding: .utf8) {
                self.parseSSDPResponse(response)
            }
        }
    }
    
    private func scanLocalNetwork() async {
        // Alternative: Scan common IP ranges
        // Get local IP address first
        var localIP = getLocalIPAddress()
        
        if let ip = localIP {
            let components = ip.split(separator: ".")
            if components.count == 4 {
                let subnet = components.prefix(3).joined(separator: ".")
                // Scan .1 to .254 on the local subnet
                await withTaskGroup(of: RokuDevice?.self) { group in
                    for i in 1...254 {
                        let ip = "\(subnet).\(i)"
                        group.addTask {
                            return await self.checkRokuDevice(at: ip)
                        }
                    }
                    
                    for await device in group {
                        if let device = device {
                            await MainActor.run {
                                if !self.discoveredDevices.contains(where: { $0.ipAddress == device.ipAddress }) {
                                    self.discoveredDevices.append(device)
                                }
                            }
                        }
                    }
                }
            }
        }
        
        await MainActor.run {
            self.isScanning = false
        }
    }
    
    private func checkRokuDevice(at ipAddress: String) async -> RokuDevice? {
        let url = URL(string: "http://\(ipAddress):8060/query/device-info")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 2.0
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse,
               httpResponse.statusCode == 200,
               let xmlString = String(data: data, encoding: .utf8) {
                
                // Parse device info from XML
                let deviceName = extractValue(from: xmlString, tag: "friendly-name") ?? "Roku Device"
                let serialNumber = extractValue(from: xmlString, tag: "serial-number")
                let deviceType = extractValue(from: xmlString, tag: "model-name")
                
                return RokuDevice(
                    name: deviceName,
                    ipAddress: ipAddress,
                    port: 8060,
                    serialNumber: serialNumber,
                    deviceType: deviceType
                )
            }
        } catch {
            // Device not found or not a Roku device
        }
        
        return nil
    }
    
    private func parseSSDPResponse(_ response: String) {
        // Parse SSDP response to extract device info
        let lines = response.components(separatedBy: "\r\n")
        var location: String?
        var server: String?
        
        for line in lines {
            if line.lowercased().hasPrefix("location:") {
                location = String(line.dropFirst(9)).trimmingCharacters(in: .whitespaces)
            } else if line.lowercased().hasPrefix("server:") {
                server = String(line.dropFirst(7)).trimmingCharacters(in: .whitespaces)
            }
        }
        
        if let location = location, let url = URL(string: location) {
            let ipAddress = url.host ?? ""
            Task {
                if let device = await checkRokuDevice(at: ipAddress) {
                    await MainActor.run {
                        if !self.discoveredDevices.contains(where: { $0.ipAddress == device.ipAddress }) {
                            self.discoveredDevices.append(device)
                        }
                    }
                }
            }
        }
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
    
    private func getLocalIPAddress() -> String? {
        var address: String?
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0 else { return nil }
        guard let firstAddr = ifaddr else { return nil }
        
        var ptr = firstAddr
        while ptr != nil {
            defer { ptr = ptr.pointee.ifa_next }
            
            let interface = ptr.pointee
            let addrFamily = interface.ifa_addr.pointee.sa_family
            
            if addrFamily == UInt8(AF_INET) {
                let name = String(cString: interface.ifa_name)
                if name == "en0" || name == "en1" || name.hasPrefix("en") {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(interface.ifa_addr, socklen_t(interface.ifa_addr.pointee.sa_len),
                               &hostname, socklen_t(hostname.count),
                               nil, socklen_t(0), NI_NUMERICHOST)
                    address = String(cString: hostname)
                    if address != nil && !address!.isEmpty {
                        break
                    }
                }
            }
        }
        
        freeifaddrs(ifaddr)
        return address
    }
}

