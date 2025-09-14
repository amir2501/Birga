//
//  HackatonApp.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/15/25.
//

import SwiftUI

@main
struct HackatonApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                Color(hexString:  "#FFF8E8")
                    .ignoresSafeArea()
                ContentView()
            }
            .tint(Color(hexString: "#FFA238")) // For accent color
        }
    }
}


extension Color {
    init(hexString: String) {
        let hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b: UInt64
        (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}
