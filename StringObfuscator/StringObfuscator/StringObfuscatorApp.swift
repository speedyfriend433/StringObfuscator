//
//  StringObfuscatorApp.swift 
//  StringObfuscator
//

import SwiftUI

@main
struct StringObfuscatorApp: App {
    @StateObject private var themeManager = ThemeManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
        }
    }
}
