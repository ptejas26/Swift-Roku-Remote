//
//  RokuAppIDs.swift
//  RokuRemote
//
//  Created on 2024
//

import Foundation

struct RokuAppIDs {
    // Popular streaming apps
    static let netflix = "12"
    static let youtube = "837"
    static let spotify = "22297"
    static let hulu = "2285"
    static let amazonPrimeVideo = "13"
    static let disneyPlus = "291097"
    static let hboMax = "61322"
    static let appleTV = "551012"
    static let plex = "13535"
    static let vudu = "13842"
    static let twitch = "45231"
    static let pandora = "28"
    static let iheartradio = "2285"
    static let plutoTV = "74519"
    static let tubi = "837"
    static let crackle = "23"
    static let redbox = "13842"
    
    // Common app IDs lookup
    static func appID(for appName: String) -> String? {
        let lowercased = appName.lowercased()
        switch lowercased {
        case "netflix": return netflix
        case "youtube": return youtube
        case "spotify": return spotify
        case "hulu": return hulu
        case "amazon prime", "prime video": return amazonPrimeVideo
        case "disney", "disney plus", "disney+": return disneyPlus
        case "hbo", "hbo max": return hboMax
        case "apple tv": return appleTV
        case "plex": return plex
        case "vudu": return vudu
        case "twitch": return twitch
        case "pandora": return pandora
        case "iheartradio": return iheartradio
        case "pluto tv", "pluto": return plutoTV
        case "tubi": return tubi
        case "crackle": return crackle
        case "redbox": return redbox
        default: return nil
        }
    }
}

