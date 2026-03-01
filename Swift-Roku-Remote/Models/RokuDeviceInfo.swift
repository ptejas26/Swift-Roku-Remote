//
//  RokuDeviceInfo.swift
//  RokuRemote
//
//  Created in 2026
//

import Foundation

struct RokuDeviceInfo: Equatable {
    let values: [String: String]
    
    func string(_ key: String) -> String? {
        values[key]
    }
    
    func bool(_ key: String) -> Bool? {
        guard let raw = values[key]?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
              !raw.isEmpty else {
            return nil
        }
        if raw == "true" { return true }
        if raw == "false" { return false }
        return nil
    }
    
    var isTV: Bool { bool("is-tv") ?? false }
    
    var supportsECSTextEdit: Bool { bool("supports-ecs-textedit") ?? false }
    var supportsECSMicrophone: Bool { bool("supports-ecs-microphone") ?? false }
    
    var supportsCECPowerControl: Bool { bool("supports-cec-power-control") ?? false }
    var supportsCECVolumeControl: Bool { bool("supports-cec-audio-volume-control") ?? false }
    
    var supportsFindRemote: Bool { bool("supports-find-remote") ?? false }
    var findRemoteIsPossible: Bool { bool("find-remote-is-possible") ?? false }
}

enum RokuDeviceInfoParser {
    static func parse(xmlData: Data) -> RokuDeviceInfo? {
        let parser = XMLParser(data: xmlData)
        let delegate = Delegate()
        parser.delegate = delegate
        
        guard parser.parse() else { return nil }
        return RokuDeviceInfo(values: delegate.values)
    }
    
    private final class Delegate: NSObject, XMLParserDelegate {
        fileprivate var values: [String: String] = [:]
        private var currentElement: String?
        private var currentText: String = ""
        
        func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
            currentElement = elementName
            currentText = ""
        }
        
        func parser(_ parser: XMLParser, foundCharacters string: String) {
            guard currentElement != nil else { return }
            currentText += string
        }
        
        func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
            guard let currentElement, currentElement == elementName else { return }
            
            // We store leaf elements (e.g. <supports-ecs-microphone>true</supports-ecs-microphone>).
            // For the root <device-info> element this will just be whitespace; we ignore it.
            let trimmed = currentText.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                values[elementName] = trimmed
            } else if values[elementName] == nil {
                // Preserve empty tags like <keyed-developer-id /> as empty string if needed later.
                values[elementName] = ""
            }
            
            self.currentElement = nil
            self.currentText = ""
        }
    }
}

