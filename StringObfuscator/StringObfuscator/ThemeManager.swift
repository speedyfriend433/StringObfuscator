//
//  ThemeManager.swift
//  StringObfuscator
//

import SwiftUI
import Combine

class ThemeManager: ObservableObject {
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
    
    init() {
        self.isDarkMode = UserDefaults.standard.bool(forKey: "isDarkMode")
    }
    
    struct Colors {
        static var background: Color {
            Color(uiColor: UIColor { traitCollection in
                traitCollection.userInterfaceStyle == .dark ?
                    UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0) : // #1C1C1F
                    UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)   // #F2F2F7
            })
        }
        
        static var secondaryBackground: Color {
            Color(uiColor: UIColor { traitCollection in
                traitCollection.userInterfaceStyle == .dark ?
                    UIColor(red: 0.17, green: 0.17, blue: 0.18, alpha: 1.0) : // #2C2C2E
                    UIColor.white
            })
        }
        
        static var tertiaryBackground: Color {
            Color(uiColor: UIColor { traitCollection in
                traitCollection.userInterfaceStyle == .dark ?
                    UIColor(red: 0.23, green: 0.23, blue: 0.24, alpha: 1.0) : // #3A3A3C
                    UIColor(red: 0.98, green: 0.98, blue: 0.99, alpha: 1.0)   // #FAFAFA
            })
        }
        
        static var primaryText: Color {
            Color(uiColor: UIColor { traitCollection in
                traitCollection.userInterfaceStyle == .dark ?
                    UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0) :
                    UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
            })
        }
        
        static var secondaryText: Color {
            Color(uiColor: UIColor { traitCollection in
                traitCollection.userInterfaceStyle == .dark ?
                    UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0) :
                    UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0)
            })
        }
        
        static var accent: Color {
            Color(uiColor: UIColor { traitCollection in
                traitCollection.userInterfaceStyle == .dark ?
                    UIColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1.0) :
                    UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
            })
        }
        
        static var border: Color {
            Color(uiColor: UIColor { traitCollection in
                traitCollection.userInterfaceStyle == .dark ?
                    UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1.0) :
                    UIColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1.0)
            })
        }
    }
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(ThemeManager.Colors.secondaryBackground)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct ButtonStyle: ViewModifier {
    var isPrimary: Bool = false
    
    func body(content: Content) -> some View {
        content
            .padding()
            .background(isPrimary ? ThemeManager.Colors.accent : ThemeManager.Colors.tertiaryBackground)
            .foregroundColor(isPrimary ? ThemeManager.Colors.secondaryBackground : ThemeManager.Colors.primaryText)
            .cornerRadius(10)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
    
    func buttonStyle(primary: Bool = false) -> some View {
        modifier(ButtonStyle(isPrimary: primary))
    }
}
